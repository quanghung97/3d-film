# Benchmark upcoming events bằng engine thật

Chạy từ `backend/`:

```sh
npm run perf:upcoming -- \
  --core-backend /Users/hungtq/Documents/personal/core-vedic/backend \
  --concurrency 10,100,1000 \
  --rounds 1 \
  --timeout-ms 10000 \
  --seed 20261017
```

Thay đường dẫn Core bằng checkout local có dependencies và `.env` kết nối được
đến DB nguồn transit. Script không dùng gRPC target hay API key triển khai trong
Lifelight `.env`, không sửa `.env`, và không chạy migration/seed DB.

`--output /absolute/path` chỉ định thư mục kết quả. Mặc định, script tạo
`backend/performance-results/upcoming-<UTC timestamp>/`, gồm `results.json`,
`report.md` và log của hai server. `--rounds` mặc định là 3; mỗi lượt đo dùng
nhóm chart mới. Có thể dùng `--help` để xem các tùy chọn.

## Luồng được đo

Ba process riêng chạy trên cùng máy:

```text
load generator → HTTP GET /api/v1/home/upcoming-transits
  → HomeController → HomeService → UpcomingTransitsService
  → VedicGrpcClient → public-vedic-sdk → gRPC qua loopback
  → InterpretationGrpcController.upcomingTransits
  → UpcomingTransitsService / facts / rules / templates / astro notes
  → các SELECT nguồn transit thật
```

Controller, service, SDK, protobuf và ánh xạ DTO dùng mã nguồn hiện tại. Phần chọn
user dùng fixture guard riêng; user, customer và natal chart nằm
trong RAM. Các dependency không thuộc endpoint này không được khởi tạo thật.
Không boot `AppModule`, scheduler, worker nghiệp vụ hoặc server đang chạy.

Các chart sinh từ ngày/giờ/nơi sinh ngẫu nhiên có seed, tính bằng Swiss Ephemeris
thật, kiểm tra không trùng birth input. Tính natal chart diễn ra trước đồng hồ
benchmark, giống endpoint production đọc một chart đã có. Benchmark hiện dùng
Vedic, trộn tiếng Việt/Anh, sáu múi giờ, horizon 30 ngày về phía trước và lookback
14 ngày hiện có của Core. Với chart đã có, service Home gọi đúng một RPC và ánh
xạ tối đa 20 card; không đọc cursor tiếp, retry để bù card hoặc mở rộng horizon
khi kết quả thưa. Không có chart thì Home trả kết quả rỗng mà không gọi RPC.

Core đọc một lần toàn bộ nguồn candidate trong phạm vi thời gian có giới hạn
bằng `reader.query(from, to, cursor, 'all')`, thay cho giới hạn nguồn 150
candidate trước đây. Giới hạn 50.000 raw row và time-window cap vẫn áp dụng;
rule, dominance, giới hạn theo house và chính sách câu chữ vẫn giữ nguyên. Core
trả tối đa 20 card cùng cursor theo candidate cuối đã dùng nếu còn nguồn. Luồng
notification planning tiếp tục theo cursor riêng; Home không dùng luồng đó.

## Không ghi DB và không dùng cache kết quả

- Lifelight không tạo ORM connection. EntityManager trong harness chỉ hỗ trợ
  `findOne` cho hai loại fixture; thao tác khác bị chặn.
- Core lưu natal chart trong RAM và gọi `ChartComputationService` trực tiếp,
  bỏ qua natal chart cache.
- Mỗi RPC tạo EntityManager fork mới, thực thi service upcoming thật và các
  SELECT nguồn thật. Không dùng cache kết quả upcoming hay ORM result cache.
- Mọi connection PostgreSQL của harness có
  `default_transaction_read_only=on`, được xác minh trước khi chạy; SQL khác
  SELECT/SHOW/WITH bị chặn thêm ở tầng ORM. Database/index initialization bị tắt.
- Template tĩnh, PostgreSQL buffer và OS page cache vẫn hoạt động bình thường.
  Đây là đo tính upcoming mới cho mỗi request, không phải thử nghiệm cold disk.

## Cách đọc số liệu

Mỗi burst chuẩn bị đủ user trước, sau đó phát request cùng một barrier. Không
retry. `maxInFlight` là số lời gọi đồng thời quan sát tại client; snapshot Core
và API có concurrency thực tế cùng CPU/memory của từng process.

TCP được kết nối trước theo nhóm nhỏ, hoàn toàn không gửi HTTP hay gọi compute
trong bước này. Request HTTP được phát cùng barrier trên các socket đã sẵn sàng.
`connectionPreparationMs` ghi riêng chi phí này. Cách đo tránh giới hạn accept
queue 128 của macOS gây lỗi kết nối giả ở burst 1.000 socket mới; không sửa OS.
Script kiểm tra số request thật vào HTTP/gRPC trước khi chấp nhận burst hợp lệ.

`durationMs` chứa tất cả request, kể cả timeout/lỗi. `successDurationMs` chỉ
chứa request thành công. Percentile dùng nearest rank. `observedRps` đếm cả
request thất bại; phải xem success/s và tỉ lệ thành công để đánh giá khả năng
phục vụ. Đây là burst load, không phải sustained capacity test.

Timeout client áp dụng cho toàn bộ HTTP operation; native gRPC deadline áp dụng
cho lời gọi RPC. Production engine không có cooperative cancellation nên có thể
vẫn tính sau deadline. Script đợi API và Core drain trước burst tiếp theo, ghi
`drainMs` và `serverCompletionElapsedMs`; timeout drain tối đa 10 phút. Nếu drain
thất bại, request đã đo vẫn được giữ trong JSON và run được đánh dấu thất bại.

Các snapshot trước/sau là số tuyệt đối. Chỉ counter và CPU được trừ để tạo delta;
không đọc chênh lệch high-water mark thành concurrency tối đa của một burst.

## Giới hạn

Kết quả mô tả engine thật chạy local trong harness. Chúng không xác nhận năng lực
server remote đang deploy, chi phí JWT/rate limiting/interceptor, network/TLS
ngoài máy hoặc truy vấn identity/chart production. Việc thay các seam này là để
giữ đúng yêu cầu random chart mà không tạo DB record; public API hiện yêu cầu
`customerId`/`chartId` đã được lưu nên không thể gửi birth input ngẫu nhiên trực
tiếp đến server triển khai mà vẫn bảo đảm tuyệt đối không ghi DB.

Các file script:

| File                                      | Trách nhiệm                                                      |
| ----------------------------------------- | ---------------------------------------------------------------- |
| `scripts/upcoming-performance.mjs`        | CLI, process isolation, orchestration, report                    |
| `scripts/upcoming-performance-client.mjs` | Barrier, concurrency, deadlines, phân phối latency               |
| `scripts/upcoming-performance-http.mjs`   | Chuẩn bị TCP, phát HTTP thật cùng barrier, phân loại lỗi         |
| `scripts/upcoming-performance-api.mjs`    | Home HTTP thật với user/identity trong RAM                       |
| `scripts/upcoming-performance-core.mjs`   | gRPC/compute thật với chart trong RAM và nguồn transit read-only |

Kiểm tra tập trung:

```sh
npm run test -- --runInBand --runTestsByPath \
  test/scripts/upcoming-performance-client.spec.ts \
  test/modules/home/services/upcoming-transits.service.spec.ts \
  test/modules/vedic/services/vedic-grpc-client.service.spec.ts \
  test/modules/home/controllers/home-language-http.spec.ts
```

Quy ước đã áp dụng: `backend-testing-conventions`, `backend-database-access`,
`backend-config-conventions`, cùng workflow API contract và verification. Test
harness bám theo `test/modules/home/controllers/home-language-http.spec.ts`;
không thêm module hoặc thay đổi API production.


## Đo server gRPC được cấu hình trong `.env`

Harness riêng cho server đang deploy:

```sh
node scripts/upcoming-performance-remote.mjs \
  --fixtures /absolute/path/fixtures.private.json \
  --output /absolute/path/new-result-directory
```

Fixture là mảng JSON gồm `customerId`, `chartId`, `mode` (`vedic`/`western`),
`currentTimezone` và `language` (`en`/`vi`) của chart đã tồn tại và thuộc API key.
Giữ file fixture riêng tư, quyền `0600`; không đưa ID hoặc thông tin sinh vào
báo cáo. Script không tạo user/chart hoặc chạy SQL. Dùng ít nhất 111 chart khác
nhau để không lặp chart giữa smoke và hai mức tải mặc định.

Script đọc target/TLS, API key và timeout từ `backend/.env`, dùng SDK `0.2.5`
qua một channel chung như Lifelight. Sau khi channel sẵn sàng và một smoke thành
công, script phát một burst 10, rồi một burst 100 nếu burst 10 thành công hết.
Mỗi request chỉ gọi `UpcomingTransits` một lần, `horizonDays: 30`, không cursor
hay retry. Có thể chọn riêng `--concurrency 10` hoặc `--concurrency 100`;
script vẫn yêu cầu smoke thành công trước burst. Một lần chạy luôn dừng các mức
còn lại khi có request thất bại, và không ghi đè thư mục kết quả đã có.

Đồng hồ đo burst không gồm discovery, chuẩn bị fixture, kết nối hoặc smoke.
Kết quả ghi `results.json` và `report.md`, gồm số chart/customer phân biệt,
latency, status gRPC, số native RPC và callback còn chờ. `maxInFlight` phản ánh
client; không chứng minh số request Core xử lý song song. Percentile bao gồm
request timeout chỉ là thời gian client chờ đến deadline; xem riêng
`successDurationMs` để biết latency của request trả thành công.

Lần đo remote chỉ bao phủ SDK → network/TLS → gRPC Core; không gồm Home HTTP,
JWT, onboarding hoặc mobile. Không quan sát được CPU, replica, phiên bản deploy,
cache hay chính sách ghi DB của server. Client không cache kết quả và không
thực hiện create/update; API hiện không có cờ buộc bypass cache phía server.
Client cancellation cũng không xác nhận Core đã ngừng tính. Nếu chạy một mức
tải riêng sau lượt lỗi, phải ghi rõ thời gian nghỉ và giới hạn quan sát drain;
không tự động lặp tải lỗi.

Lần đo ngày 16/10/2026 chạy 10 và 100 ở hai invocation riêng sau thời gian
nghỉ được ghi lại; không gửi lại burst 10 bị timeout. Mỗi mức dùng chart khác
nhau trong burst, nhưng chart có thể lặp giữa hai invocation.

Báo cáo lần đo ngày 16/10/2026:
[upcoming-performance-report-2026-10-16.md](upcoming-performance-report-2026-10-16.md).
