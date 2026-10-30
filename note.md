| ID | Tên/Trigger | Đối tượng | Nội dung message | Thời điểm gửi |
| :--- | :--- | :--- | :--- | :--- |
| **N-ASK-05** | The Priest trả lời Ask xong (sealed) | Mọi tier (chủ câu hỏi) | "✉️ The Priest đã gửi thư cho bạn. Chạm để mở phong bì." | Ngay khi AI generate xong $\rightarrow$ `ASK_TURN answered`. Tap $\rightarrow$ mở S-03-02 (Letters), không auto mở nội dung |
| **N-SYNA-05** | The Priest trả lời Synastry xong (sealed) | Mọi tier (chủ yêu cầu) | "✉️ The Priest đã gửi thư tương hợp cho bạn. Chạm để mở phong bì." | Ngay khi `SYNASTRY_TURN answered`. Tap $\rightarrow$ mở S-10-02 |
| **N-PAY-05** | Nhắc nâng cấp Pro | Free user (dừng khi lên Pro) | "✨ Mở khóa toàn bộ luận giải sâu với Pro — chỉ từ $4.99/tháng. Xem ngay." | **Weekly, Thứ 3 14:00** theo timezone thiết bị; tap $\rightarrow$ paywall |
| **N-TIP-01** | "Bạn có biết" — tip chiêm tinh Vệ đà | Mọi tier | "🔭 Bạn có biết: [nội dung tip]" | **Weekly, Thứ 5 09:00** theo timezone thiết bị; nội dung lấy từ danh sách tip sẽ dùng ở core-vedic |

- Các mốc đại vận, tiểu vận, tiểu tiểu vận sắp diễn ra trước đó khoảng 3 ngày vào 16h chiều của timezone thiết bị. Do tính phân cấp "thay đổi đại vận thì tiểu vận, tiểu tiểu vận thay đổi theo", "thay đổi tiểu vận, thì tiểu tiểu vận thay đổi theo" trong case này chỉ có notification của cấp bậc cao hơn được bắn notification

-  Ví dụ: "Bạn sắp đến đại vận sao Thổ, hãy ask Priest để xem vận này ảnh hưởng gì đến bạn", Action ấn vào sẽ có sẵn câu hỏi.
```
{Đại vận hành tinh C + {khoảng thời gian của đại vận X1-Y1}} ảnh hưởng đến tôi thế nào?
{Tiểu vận hành tinh B + {khoảng thời gian của tiểu vận X2-Y2}} trong {đại vận hành tinh C} ảnh hưởng đến tôi thế nào?
{Tiểu tiểu vận hành tinh A + {khoảng thời gian của tiểu tiểu vận X3-Y3}} trong {tiểu vận hành tinh B}. trong {đại vận hành tinh C} ảnh hưởng đến tôi thế nào?. 
```

- Sự kiện sắp diễn ra sắp tới ở màn Home của mobile upcoming events và countdown X ngày còn lại tức là bốc upcoming events tương lai thì sẽ notification câu hỏi/ nội dung 1 title + đi kèm action hãy vào app check xem nội dung là gì.


