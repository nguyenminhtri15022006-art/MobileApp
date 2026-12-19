# QUY TẮC NGHIỆP VỤ & QUY ƯỚC TRIỂN KHAI — SPA BẢO THY

> **Nguyên tắc tối cao (Mục C.1)**:
> Khi có khác biệt giữa **ảnh tham chiếu cũ** và **đặc tả Word**, **QUY TẮC TRONG WORD LUÔN ĐƯỢC ƯU TIÊN**.
> Các ảnh màu xanh cũ chỉ tham khảo bố cục/thành phần — **màu sắc, font chữ, nút lưu trực tiếp và số liệu cố định trên ảnh cũ KHÔNG được bê nguyên sang code**.

---

## 1. Quy tắc kỹ thuật Flutter / Dart bắt buộc cho dự án này
1. **Flutter 3.50.1 / Dart 3.14.0**:
   - Dùng `import 'package:material_ui/material_ui.dart';` (KHÔNG dùng `package:flutter/material.dart` vì bị deprecate từ v3.47).
   - Dùng null-aware list element `?widget` thay vì `if (widget != null) widget!` (lint `use_null_aware_elements`).
   - Font `BeVietnamPro` đã nhúng offline trong `assets/fonts/` — **KHÔNG cài `google_fonts` hay plugin native cần Windows Developer Mode symlink**.
2. **Kiểm tra chất lượng bắt buộc**:
   - Mọi màn mới phải chịu được khung hẹp `390×844dp` (kể cả dưới font `Ahem` của `flutter test` — luôn bọc `Text` trong `Expanded`/`Flexible` khi đặt trong `Row`).
   - Sau mỗi thay đổi: chạy `dart analyze lib test` (0 issues) và `flutter test` (100% pass).
3. **Phạm vi FE mô phỏng (B.7 & C.1)**:
   - Không kết nối Backend/DB/API/thanh toán/Wi‑Fi thật.
   - Mọi thao tác cập nhật trực tiếp vào `SpaAppState` / `InMemorySpaRepository` để liên thông xuyên 5 vai trò trong phiên demo và có thể bấm `Reset` khôi phục.

---

## 2. Tóm tắt 23 Quy định nghiệp vụ (`QD01–QD23`)

### A. Ca làm & Chấm công (`QD01–QD03`)
- **Khung ca đã chốt**:
  - `Ca 1`: `08:30 – 14:00`
  - `Ca 2`: `13:30 – 19:00` *(chồng 30 phút để bàn giao)*
  - `Ca phát sinh`: mục ngang hàng, có khung giờ & nhân sự riêng.
- **Xếp ca (`NT32`, `NT33`)**:
  - Số **9 người/ca chỉ là gợi ý**, KHÔNG giới hạn trần (luôn hiện nút `Xếp ca` để thêm người thứ 10+).
  - Ca chưa có người chỉ hiện `+ Xếp ca`; ca đã có người hiện cả `Xếp ca` và `Chỉnh sửa ca`.
  - Cấm xếp 1 nhân viên vào 2 ca chồng thời gian (kể cả Ca 1 + Ca 2 cùng ngày vì chồng 13:30–14:00) hoặc ngày đã duyệt nghỉ.
  - Quản lý liên hệ nhân viên nhận ca phát sinh **ngoài ứng dụng** (checkbox xác nhận), **KHÔNG có tính năng gửi lời mời ca trong app**.
- **Chấm công realtime (`NT13`, `NT19`, `NT34`)**:
  - Chủ Spa miễn chấm công. Vào sớm tính công thường từ đầu ca; ra muộn chỉ tính tăng ca khi Quản lý duyệt.
  - Lúc ca đang diễn ra (mốc demo `10:00`): đã vào chưa ra = **`Đang làm`** (KHÔNG báo thiếu giờ ra hay đủ công); chưa có mốc vào = **`Chưa ghi nhận vào ca`** (không kết luận vắng).
  - Trong ca đang diễn ra: Quản lý được bổ sung/sửa giờ vào (có lý do), **KHÓA nhập trước giờ ra tương lai**.
  - Sửa công luôn giữ **mốc chấm gốc bất biến**, lưu mốc hiệu lực mới, người sửa, thời gian, lý do và lịch sử.

### B. Đặt lịch, Đến trễ, Combo & Liệu trình (`QD04–QD08`, `QD12–QD14`)
- **Kiểm tra nguồn lực (`QD04–QD05`, `NT01`, `NT06`, `NT27`)**:
  - **Lưới mốc giờ đặt**: Các mốc giờ bắt đầu hiển thị cách nhau **30 phút** (`08:30`, `09:00`, `09:30`, `10:00`, `10:30`, ...).
  - **Công thức chiếm phòng/giường (bắt buộc)**:
    - `Thời điểm rảnh thực tế = Giờ bắt đầu + Thời lượng dịch vụ + 15 phút dọn phòng`.
    - Mốc 30 phút kế tiếp cho cùng phòng/giường phải **`>= Thời điểm rảnh thực tế`** (làm tròn lên mốc 30p tiếp theo).
    - **Ví dụ chuẩn**: Dịch vụ `30 phút` đặt lúc `09:30` → phục vụ `09:30–10:00`, dọn phòng `10:00–10:15` → **mốc `10:00` KHÔNG được đặt** (chỉ mở từ **`10:30`** cho phòng/giường đó). Tương tự, dịch vụ `60 phút` đặt `13:30` → xong `14:30`, dọn xong `14:45` → mốc kế tiếp là **`15:00`**.
    - Một mốc `slot` chỉ hiển thị là đặt được nếu tồn tại ít nhất 1 tổ hợp **(Phòng/giường + Thiết bị + KTV đủ chuyên môn & có ca)** hoàn toàn không giao nhau trong suốt khoảng `[slot, slot + thời lượng + 15p dọn]` và không trùng lịch của khách.
  - Sức chứa vật lý (phòng trống) KHÔNG thay thế điều kiện đủ KTV. Gợi ý KTV rảnh chờ lâu nhất.
- **Đặt online (`QD09`, `QD12`, `NT02`, `NT07`)**:
  - Khóa/giữ đủ toàn bộ nguồn lực **10 phút**, yêu cầu cọc **30% tổng giá sau giảm** (làm tròn đồng).
  - Chụp giá, thời lượng, chính sách tại lúc xác nhận (đổi giá danh mục sau này không đổi lịch/bill cũ).
  - Hết 10 phút trả chỗ; tiền về muộn ghi 1 lần để đối soát, không tự hồi sinh lịch hết hạn.
- **Khách đến & đến trễ (`QD06`, `NT08`, `NT29`)**:
  - Ghi `Giờ khách đến` tách riêng `Giờ bắt đầu phục vụ`.
  - Sau **15 phút** chưa đến: nhắc Lễ tân liên hệ (không tự gán Không đến).
  - Rút ngắn dịch vụ chỉ khi dịch vụ cho phép & khách đồng ý.
  - Chỉ được ghi **`Không đến`** từ **phút 30** sau khi đã liên hệ.
- **Đổi & Hủy lịch (`QD07`, `NT09`)**:
  - Đổi lịch: giữ nguồn lực giờ mới trước khi trả giờ cũ, giữ nguyên cọc.
  - Khách hủy trước giờ hẹn **≥ 2 giờ**: hoàn **80% cọc** (giữ 20%).
  - Khách hủy **< 2 giờ** hoặc **Không đến**: giữ **100% cọc**.
  - Spa hủy: khách chọn đổi giờ giữ cọc hoặc hoàn **100% cọc**.
  - Duyệt hoàn ≠ thực chi hoàn (chỉ ghi thực chi vào ca chuyển tiền thành công — `NT31`).
- **Combo & Liệu trình (`QD13–QD14`, `NT03–NT05`)**:
  - **Combo**: 1 dòng giá gói trong bill & 1 lượt trong báo cáo, nhưng theo dõi từng dịch vụ thành phần khi phục vụ.
  - **Liệu trình**: ≥ 2 buổi, cách nhau ≥ 1 ngày; chỉ giữ chỗ khi đủ nguồn lực cho **cả chuỗi**.
- **Quyền xác nhận hoàn thành (`QD08`, `NT20`, `NT28`)**:
  - **KTV KHÔNG tự bấm hoàn thành** trên app! KTV chỉ xem lượt & báo Lễ tân; **Lễ tân** ghi mốc bắt đầu và xác nhận hoàn thành từng dịch vụ/thành phần/buổi.
  - Không tự hoàn thành theo giờ dự kiến; bấm lặp không tăng lượt/buổi đã dùng. Lượt kéo qua 14:00 bàn giao Ca 2 và tính hoàn thành cho ca xác nhận.

### C. Hóa đơn, Bill đã xóa & Phiếu chốt ca (`QD09–QD11`, `QD20`, `TT05`)
- **Xóa bill nội bộ (`NT21`, `NT22`, `NT30`, `NT42`)**:
  - Lễ tân được xóa bill (chưa hoặc đã thanh toán) **có hiệu lực ngay** sau khi nhập lý do bắt buộc — **KHÔNG có luồng xin duyệt trước hay từ chối xóa trong app**.
  - Bill đã xóa đóng góp **`0đ` doanh thu, `0` lượt hoàn thành, `0đ` còn thu**; giữ bản gốc chỉ đọc.
  - Khoản tiền đã thu của bill xóa KHÔNG biến mất và KHÔNG tự hoàn — nằm ở dòng đối soát riêng **`Bill đã xóa – chờ đối soát`** cho đến khi hoàn thực tế hoặc gắn bill thay thế.
  - Chỉ có 1 sự kiện nguồn: vào **`Cần kiểm tra`** của Chủ Spa và **`Nhật ký`** của Quản lý chi nhánh. Hai người xem và bấm **`Xác nhận đã kiểm tra`** độc lập (tách riêng với mốc `Đã xem`). Lý do vô lý xử lý ngoài đời.
- **Phiếu chốt ca (`QD11`, `NT10–NT12`)**:
  - Tách bạch: Giá trị dịch vụ hoàn thành theo ca xác nhận vs Thực thu/cọc/hoàn theo ca giao dịch thực tế.
  - Cọc nhận ca trước chỉ để khấu trừ, KHÔNG cộng lại thực thu ca sau.
  - Phiếu đã chốt là **bản chụp bất biến**; điều chỉnh sau chốt ghi sự kiện mới ở kỳ sau.

### D. Kho & Kiểm kê (`QD17`, `NT38–NT40`)
- Kho Quản lý có 3 tab: `Tồn kho` (đề nghị nhanh), `Đặt hàng` (đề nghị chính), `Lịch sử` (tách `Yêu cầu đã tạo` & `Nhập kho`).
- `Kiểm kê cuối ca` là mục **riêng trong Điều hành**: Lưu nháp không đổi tồn; `Xác nhận kiểm kê` điều chỉnh tồn theo số thực đếm (biến động kiểm kê, không phải phiếu nhập); bấm `Để sau` ở gợi ý đặt hàng vẫn giữ kết quả kiểm kê.
- Chủ Spa duyệt đề nghị **KHÔNG làm tăng tồn**; chỉ **Phiếu nhập kho thực tế** theo số thực nhận mới tăng tồn.

### E. Lương & Chính sách (`QD18`, `NT24`, `NT36–NT37`, `NT53`)
- 5 nhóm (`Lương chức vụ`, `Phạt`, `Phụ cấp` có `Ca phát sinh`, `Hệ số ngày lễ`, `Quy định tăng ca`) đều dùng chung luồng: `Đang áp dụng → Tạo đề xuất → Xem trước & gửi Chủ Spa → Lịch sử đề xuất`.
- **Quản lý KHÔNG có nút lưu trực tiếp mức áp dụng mới** (kể cả Phạt & Ngày lễ — ghi đè nút lưu trên ảnh cũ `phat.png`, `le.png`).
- Mức mới chỉ có hiệu lực từ ngày đã duyệt; kỳ lương đã chốt giữ bản chụp.
- Phụ cấp ca phát sinh chỉ tính **1 lần** khi ca có công xác nhận, không trùng tăng ca.

### F. Phạm vi chi nhánh, Nhật ký, Doanh thu & Màn chung (`QD19`, `QD21–QD23`)
- **Cô lập chi nhánh (`NT26`, `NT46`)**: Quản lý khóa cứng 1 chi nhánh (`CN Quận 3`) — không có bộ chọn `Tất cả chi nhánh` hay `Chuyển chi nhánh`. Chủ Spa xem & lọc nhiều chi nhánh.
- **Nhật ký (`NT43`)**: 1 nguồn sự kiện chung, tab cuộn ngang, bộ chọn 1 ngày hoặc khoảng ngày, tab `Tất cả` luôn xếp **mới nhất trước**. Không đặt nút duyệt ở Nhật ký.
- **Doanh thu Chủ Spa (`NT25`, `NT44`, `NT45`)**: 2 chiều `Chi nhánh → Dịch vụ` và `Dịch vụ → Chi nhánh` dùng cùng tập dòng phân bổ (chia giảm giá chung theo tỷ trọng + xử lý đồng lẻ) → **tổng 2 chiều luôn bằng nhau**. Kỳ chứa ca chưa chốt ghi `Tạm tính`.
- **Tài khoản & Hồ sơ (`QD15–QD16`, `NT15–NT16`, `NT52`)**: Nhân viên dùng mật khẩu tạm bắt buộc đổi MK lần đầu; chỉ tự sửa SĐT/Email cá nhân, không tự sửa vai trò/chi nhánh/chức vụ/lương.
