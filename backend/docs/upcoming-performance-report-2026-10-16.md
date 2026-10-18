# Kết quả đo Upcoming Events trên Core dev qua gRPC — 16/10/2026

**Lần đo 10 user có 0/10 request thành công trước deadline 30 giây. Lần đo riêng 100 user có 10/100 request thành công và 90 timeout.** Đây là kết quả trên đích Core dev đang được `.env` trỏ tới. Endpoint chưa đáp ứng tốt hai burst đã thử với deadline đã chọn; chưa có bằng chứng để xác định bottleneck hoặc kết luận cấu hình auto scale hiện tại.

Hai burst chạy ở hai thời điểm và trên hai cohort chart được chọn ngẫu nhiên riêng. Việc lần 100 user có request thành công trong khi lần 10 user không có **không chứng minh 100 user nhanh hơn, hoặc auto scale đã hoạt động**.

## Phạm vi và cách đo

- Đích thực tế: **grpc-core-vedic-dev.geniport.com:443**, TLS bật, lấy từ cấu hình `.env`. Không sửa `.env` và không deploy trong hai lần đo.
- Đo trực tiếp gRPC `UpcomingTransits` bằng **public-vedic-sdk 0.2.4**. Mỗi lần chạy dùng một SDK client/channel chung, chờ channel sẵn sàng rồi gửi một smoke request trước burst.
- Mỗi user gửi đúng một request với chart đã có, `horizonDays: 30`, bỏ `lookbackDays` để server dùng mặc định dự kiến 14 ngày, không truyền cursor. Không retry, không theo trang tiếp theo, không thêm cache-buster.
- Deadline native và watchdog client đều đặt **30.000 ms**. Thời gian chờ channel và hai smoke request được ghi riêng, không cộng vào latency của các burst.
- Tổng cộng **112 native gRPC calls**: 110 request đo và 2 smoke. Lần 100 chạy riêng, không chạy lại burst 10.
- Đây là đích Core **dev đã deploy**. Chưa xác minh revision đang chạy có chứa những tối ưu trong source local hay không. Kết quả không đại diện cho riêng bản code local đã tối ưu.

Phép đo bao gồm round trip gRPC và xử lý response của SDK. Nó không bao gồm API Home HTTP của Lifelight, mobile, luồng tạo tài khoản, onboarding hoặc thời gian render màn Home.

## Dữ liệu đầu vào

Chuẩn bị được **113 chart khác nhau thuộc 67 customer**, gồm 56 chart Vedic và 57 chart Western. Việc chuẩn bị sử dụng REST GET trên dữ liệu hiện có và nằm ngoài thời gian đo gRPC. Một lượt chuẩn bị ban đầu timeout trước khi checkpoint, nên không khẳng định tổng số request discovery chính xác.

| Burst thực tế | Chart khác nhau | Customer khác nhau | Vedic | Western | VI / EN |
|---|---:|---:|---:|---:|---:|
| 10 user | 10 | 8 | 6 | 4 | 5 / 5 |
| 100 user, lần riêng | 100 | 62 | 48 | 52 | 47 / 53 |

Không lặp chart trong từng lần chạy, kể cả giữa smoke và burst của lần đó. **Chart có thể được dùng lại giữa hai lần chạy.** Subject reference được hash với salt riêng theo mỗi lần, nên không dùng các reference đó để cộng thành một số chart duy nhất chung cho cả hai lần.

## Kết quả thực tế

| Lần chạy | Channel sẵn sàng, loại khỏi burst | Smoke, loại khỏi burst | Card từ smoke |
|---|---:|---:|---:|
| Lần đầu: 10 user | 2.717,89 ms | 4.892,01 ms | 17 |
| Lần riêng: 100 user | 546,03 ms | 2.625,27 ms | 17 |

| Burst | Request đo | Thành công | Timeout | Lỗi khác | Max đang chờ đồng thời |
|---|---:|---:|---:|---:|---:|
| 10 user | 10 | 0 | 10 | 0 | 10 |
| 100 user, lần riêng | 100 | 10 | 90 | 0 | 100 |

Latency của **request thành công**:

| Burst | Số mẫu thành công | Nhỏ nhất | p50 | p95 | Lớn nhất |
|---|---:|---:|---:|---:|---:|
| 10 user | 0 | Không xác định | Không xác định | Không xác định | Không xác định |
| 100 user, lần riêng | 10 | 6.259,57 ms | 15.362,45 ms | 25.072,74 ms | 25.072,74 ms |

Trong burst 100, số thành công theo mode là **4/48 Vedic** và **6/52 Western**. Mẫu này chưa đủ để kết luận mode nào có hiệu năng tốt hơn.

Thời gian client kết thúc chờ của **toàn bộ attempt**, bao gồm timeout:

| Burst | Thời gian toàn burst | p50 toàn attempt | p95 toàn attempt | Lớn nhất toàn attempt | Dispatch delay lớn nhất |
|---|---:|---:|---:|---:|---:|
| 10 user | 30.007,58 ms | 30.005,72 ms | 30.005,91 ms | 30.005,91 ms | 1,69 ms |
| 100 user, lần riêng | 30.015,77 ms | 30.005,86 ms | 30.008,86 ms | 30.009,37 ms | 6,39 ms |

**Các percentile toàn attempt khoảng 30 giây phản ánh deadline/watchdog client, không phải thời gian server xử lý xong.** Burst 10 không có latency thành công: trong JSON, `successDurationMs.count` bằng 0 và các percentile bằng `null`. Với burst 100, p50/p95 thành công chỉ mô tả 10 request đã trả kết quả; chúng bỏ ngoài 90 request timeout nên không đại diện cho trải nghiệm của cả 100 user. Không thể suy ra thời gian xử lý cuối cùng của các request timeout.

Trường `observedRps` trong dữ liệu thô là tốc độ client kết thúc chờ của cả response lẫn timeout, không phải throughput thành công hoặc công suất ổn định của server.

Native status của các request đo:

| Burst | Code 0 — OK | Code 4 — DEADLINE_EXCEEDED | Code 1 — CANCELLED |
|---|---:|---:|---:|
| 10 user | 0 | 1 | 9 |
| 100 user, lần riêng | 10 | 0 | 90 |

Các CANCELLED xuất hiện sau khi watchdog client hết 30 giây và gọi cancel. Hai smoke đều có native status 0. Lần đầu nhận đủ 11 callbacks/11 calls; lần riêng nhận đủ 101 callbacks/101 calls; không còn callback chờ phía client khi ghi kết quả và không ghi nhận SDK mapping failure. **Callback kết thúc ở client không chứng minh computation phía server đã dừng hoặc hàng đợi đã drain.**

## Vì sao mức 100 chạy ở một lần riêng

Lần đầu có cơ chế dừng: burst 10 timeout nên **mức 100 bị bỏ qua trong lần chạy đầu**, với lý do `10-user-timeout-or-error; remote drain unknown`. Evidence lần đầu được giữ nguyên.

Sau đó thực hiện yêu cầu đo mức 100 bằng một lần chạy riêng, chỉ chọn `--concurrency 100`. Trước lần riêng có khoảng nghỉ **403.903,401 ms, khoảng 6 phút 44 giây**, tính từ lần đầu kết thúc đến mốc chuẩn bị lần tiếp theo. Harness chờ channel mới sẵn sàng và yêu cầu smoke mới thành công rồi mới gửi burst 100. Không chạy lại burst 10, không retry các request đã timeout.

**Khoảng nghỉ và smoke thành công không chứng minh server đã drain.** `run-context.json` ghi rõ `serverDrainObserved: false` và `crossRunChartReusePossible: true`. Công việc còn tiếp tục từ lần trước vẫn là khả năng chưa quan sát được. Hai cohort, thời điểm, trạng thái tải và cache có thể khác nhau; không dùng hai burst này như một phép so sánh có kiểm soát để giải thích auto scale.

## Có phải do giới hạn connection gRPC?

**Chưa xác định được.** Mỗi channel đã sẵn sàng và smoke thành công; harness ghi nhận tối đa 10 và 100 request đang chờ đồng thời ở client, với dispatch delay tối đa tương ứng 1,69 và 6,39 ms. Điều này xác nhận phía client đã khởi phát burst, nhưng không chứng minh mọi request cùng bắt đầu tính toán trên server.

Không có dữ liệu về giới hạn concurrent streams, queue của proxy/server, số worker, CPU, RAM, replica, autoscaling hoặc revision đang deploy. Timeout cũng có thể liên quan đến chi phí tính toán, tranh chấp tài nguyên hoặc hàng đợi. Không nên quy nguyên nhân cho số connection từ riêng các mã DEADLINE_EXCEEDED/CANCELLED này. Kết quả chưa đủ để khẳng định hệ thống auto scale hiện tại chấp nhận được cho workload này.

Để xác định bottleneck ở bước tiếp theo, cần đối chiếu đúng revision deploy với thời điểm đo, ghi nhận thời điểm nhận/bắt đầu/kết thúc mỗi RPC và đo queue time, CPU cùng số worker/replica. Cần quan sát computation phía server sau cancel trước khi lập một lần đo tiếp theo. Báo cáo này không thực hiện thêm load.

## Cache, DB và giới hạn kết luận

Harness chỉ gọi endpoint đọc bằng chart đã có; không gửi create/update, không tạo chart hoặc tài khoản. Giai đoạn chuẩn bị chỉ dùng REST GET. Không có thao tác ghi DB trực tiếp từ client benchmark.

Tuy nhiên, benchmark từ xa không ép hoặc xác minh được server chạy read-only, bỏ cache, hay không ghi side effect như log truy cập/xác thực. Dùng chart khác nhau giúp tránh lặp input trong từng lần chạy, nhưng không chứng minh cache phía server trống. Do đó đây là phép đo round trip thực tế trên đích `.env` với dữ liệu chart hiện có; **không phải kết quả đã được xác nhận là hoàn toàn không cache hoặc không ghi DB phía server**.

Mỗi mức chỉ có một burst và hai mức chạy riêng. Không dùng kết quả này để tính phần trăm cải thiện so với benchmark local, kết luận tối ưu local đã được deploy, hoặc kết luận thời gian onboarding/Home đã được giải quyết.

## Bằng chứng

- [Kết quả lần đầu: smoke + burst 10](../performance-results/upcoming-remote-2026-10-16/results.json) và [báo cáo tự sinh](../performance-results/upcoming-remote-2026-10-16/report.md).
- [Kết quả lần riêng: smoke + burst 100](../performance-results/upcoming-remote-2026-10-16/100-after-cooldown/results.json), [báo cáo tự sinh](../performance-results/upcoming-remote-2026-10-16/100-after-cooldown/report.md) và [bối cảnh cooldown/lựa chọn mức 100](../performance-results/upcoming-remote-2026-10-16/100-after-cooldown/run-context.json).
- [Tóm tắt chuẩn bị dữ liệu](../performance-results/upcoming-remote-2026-10-16/discovery-summary.json): số chart/customer và mode; số lượt discovery được ghi nhận không bao gồm chắc chắn mọi attempt ban đầu.
- [Harness remote](../scripts/upcoming-performance-remote.mjs) và [runner dùng chung](../scripts/upcoming-performance-client.mjs). Mỗi file kết quả ghi phiên bản SDK và SHA-256 của harness/helper/SDK dùng ở lần đó.

| Lần chạy | Bắt đầu, UTC | Kết thúc, UTC |
|---|---|---|
| Lần đầu | 2026-10-16T16:11:49.129Z | 2026-10-16T16:12:26.763Z |
| Lần riêng mức 100 | 2026-10-16T16:19:10.929Z | 2026-10-16T16:19:44.135Z |

Đối chiếu giờ server theo UTC khi tìm log. Các fixture có ID thật được giữ ở file private local và không đưa vào báo cáo này.

## Kiểm tra và phạm vi thay đổi

Các kiểm tra đã thực hiện cho harness: Node syntax, Prettier, giới hạn lựa chọn concurrency qua CLI ở chế độ offline, source review độc lập và kiểm tra invariants của hai file kết quả JSON đều đạt. Đây là thay đổi scripts/docs; không thay đổi runtime code của ứng dụng hoặc layout module, và không có tuyên bố đã chạy full build.

Đã áp dụng `AGENTS.md` ở workspace root và backend. Controller đã đọc các canonical skill `backend-config-conventions`, `backend-database-access`, `backend-testing-conventions`, cùng root `systematic-debugging` và `verification-before-completion`. Riêng báo cáo này là thay đổi tài liệu, không có backend convention skill bổ sung hoặc yêu cầu đối chiếu layout với sibling module.
