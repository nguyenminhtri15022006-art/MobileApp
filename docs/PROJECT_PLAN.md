# KẾ HOẠCH HOÀN THÀNH DỰ ÁN FE — SPA BẢO THY

> **Phạm vi**: Flutter Frontend (FE) tương tác đầy đủ với dữ liệu mẫu có cấu trúc, `InMemorySpaRepository` mô phỏng trong bộ nhớ và điều hướng thật cho cả **5 vai trò** (`Quản lý`, `Lễ tân`, `KTV`, `Chủ Spa`, `Khách hàng`).
> **Không thuộc phạm vi hiện tại**: Backend/REST API thật, Database, cổng thanh toán thật, chấm công Wi‑Fi/vân tay thật, đồng bộ đa thiết bị thật.
> **Nguồn chân lý**: `Dac_ta_luong_va_duong_dan_anh_Spa_Bao_Thy_cho_Agent.docx` + 70 ảnh trong `giaodien/`.

---

## Tổng quan lộ trình (6 Đợt triển khai)

| Đợt | Trọng tâm | Mã luồng & Ảnh tham chiếu | Trạng thái |
|---|---|---|---|
| **Đợt 1** | Nền tảng Flutter + Design System/UI Kit vàng–kem + Tầng Dữ liệu 2 chi nhánh + Auth + Dùng chung | `Formatchinh.png`, `Chung/` (8 ảnh), `TC01–TC06`, `B01–B08` | **HOÀN THÀNH** |
| **Đợt 2A** | Quản lý (Cụm 1): Điều hành + Nhân sự & Ca làm + Lương & Chính sách | `dieuhanh.png`, `NhanSuVaCaLam/` (13 ảnh), `LuongVaChinhSach/` (8 ảnh) · `QL01–QL05`, `QL11` | **HOÀN THÀNH** |
| **Đợt 2B** | Quản lý (Cụm 2): Công việc + Cần xử lý + Chi nhánh + Phục vụ + Kho & Kiểm kê + Báo cáo & Nhật ký | `CongViec/` (2), `CanXuLy/` (1), `ChiNhanh/` (1), `PhucVu/` (3), `Kho/` (2), `BaoCaoVanHanh/` (7), `DoiSoat/` (1) + `QL07` · `QL06–QL10`, `QL12–QL14` | **HOÀN THÀNH** |
| **Đợt 3** | Kỹ thuật viên (KTV) + Lễ tân | `KTV/` (2 ảnh), `LeTan/` (4 ảnh) + `LT03–LT05`, `LT08` · `KTV01–KTV03`, `LT01–LT08` | **HOÀN THÀNH** |
| **Đợt 4** | Chủ Spa (OWNER — đa chi nhánh) | `ChuSpa/` (16 ảnh: `Doanhthu/`, `CanDuyet/`, `QuanLy/`) · `CS01–CS06` | **HOÀN THÀNH** |
| **Đợt 5** | Ứng dụng Khách hàng (không có ảnh riêng — dựng trên cùng UI Kit vàng–kem) | `KH01–KH04` (Khám phá, Đặt lẻ + cọc 30%/giữ 10p, Combo & Liệu trình, Lịch của tôi + Đổi/Hủy/Hoàn) | **HOÀN THÀNH** |
| **Đợt 6** | Kiểm thử chéo xuyên 5 vai trò + Nghiệm thu FE + Tinh chỉnh cuối | Đối chiếu `QD01–QD23`, `NT01–NT53` (phần FE), `dart analyze = 0`, `flutter test` 12/12 xanh, build APK debug xanh, responsive `390×844` | **HOÀN THÀNH** |

---

## Chi tiết các đợt còn lại

### Đợt 2B — Hoàn thiện toàn bộ Quản lý chi nhánh (`CN Quận 3`)
1. **Công việc (`QL14` — `dscv.png`, `giaoviectudong.png`)**:
   - Danh sách mẫu công việc (yêu cầu ảnh bằng chứng bắt buộc, chức vụ áp dụng, thời hạn trước khi hết ca, toggle Quản lý duyệt kết quả), Tạo/Sửa/Ngừng áp dụng, tab `Lịch sử cấu hình`.
   - Giao việc tự động: tab `Lịch giao việc`, `Tạo lịch giao`, `Xem trước & kích hoạt` (chống trùng việc khi NV có 2 vai trò), tab `Kết quả thực hiện` (xem ảnh bằng chứng, Duyệt / Yêu cầu làm lại có lý do).
2. **Cần xử lý (`QL06` — `duyetnv.png` & `QL07` — không có ảnh riêng)**:
   - Duyệt yêu cầu nhân viên (`Chờ duyệt` / `Đã xử lý`, chip lọc loại, kiểm tra thiếu hụt nhân sự ca `9/9 → 8/9`, modal xác nhận duyệt/từ chối có lý do → đồng bộ về `myRequests` & lịch ca).
   - Ngoại lệ lịch do Lễ tân chuyển (`QL07`): chỉ hiển thị lịch nguồn, nguồn lực đã kiểm tra, lý do Lễ tân chuyển; có nút mở sang `Xếp ca` hoặc `Lịch phục vụ` — **không tự sinh gợi ý hay lời mời ca trong app**.
3. **Chi nhánh (`QL13` — `chinhanh.png`)**:
   - Màn chỉ xem thông tin `CN Quận 3` (không có nút chuyển chi nhánh hay `Tất cả chi nhánh`).
4. **Phục vụ (`QL08` — `Cacluotdieuphoi.png`, `xacnhandieuphoi.png`, `phucvutrongngay.png`)**:
   - `Lượt cần điều phối` (`Cần xử lý` / `Đã xử lý`, lọc Phòng/giường & KTV), `Chỉnh phân công` (kiểm tra phòng trống/bảo trì/bận + 15 phút dọn + KTV rảnh, xem trước thay đổi, modal xác nhận).
   - `Tình trạng phòng / giường` (tính cả 15 phút dọn đệm) & `Lịch phục vụ trong ngày` (lọc Ca/Trạng thái/KTV/Phòng + Chi tiết lượt).
5. **Kho & Kiểm kê cuối ca (`QL09` — `tonkho.png` & `QL10` — `kiemke.png`)**:
   - `Kho` 3 tab: `Tồn kho` (cảnh báo dưới ngưỡng, chi tiết mặt hàng, nút `+` thêm vào đơn nháp), `Đặt hàng` (lập đơn đề nghị nhập gửi Chủ Spa — chưa tăng tồn), `Lịch sử` (2 sub-tab `Yêu cầu đã tạo` & `Nhập kho` + luồng Quản lý ghi **Phiếu nhập kho thực tế** mới tăng tồn!).
   - `Kiểm kê cuối ca` là mục **tách riêng** trong Điều hành: Lưu nháp (không đổi tồn) → `Xác nhận kiểm kê` (tạo biến động kiểm kê cập nhật tồn, gợi ý mặt hàng dưới ngưỡng; bấm `Để sau` giữ nguyên kết quả kiểm kê).
6. **Báo cáo vận hành & Đối soát (`QL12` — `hieusuatdv.png`, `hieusuatnv.png`, `chamcong.png`, `doica.png`, `tangca.png`, `doisoat.png`, `nhatkyvanhanh1.png`, `nhatkyvanhanh2.png`)**:
   - `Hiệu suất phục vụ` (3 tab `Tổng quan` + biểu đồ 7 ngày, `Theo KTV`, `Theo dịch vụ` → Chi tiết → Danh sách lượt nguồn).
   - `Nhân sự & chấm công` (4 tab `Tổng quan`, `Chấm công`, `Đổi ca & nghỉ`, `Tăng ca` → Chi tiết).
   - `Đối soát ca` (`Cần kiểm tra / Đã cân / Chưa chốt` → Chi tiết bảng tính tiền mặt & khoản ngoài quỹ tiền mặt → Chứng từ & cần kiểm tra).
   - `Nhật ký vận hành` (tab cuộn ngang, bộ chọn 1 ngày / khoảng ngày `SpaDateSelection`, `Tất cả` xếp mới nhất trước, 4 màn chi tiết: Đổi lịch, Xóa bill + nút `Xác nhận đã kiểm tra` độc lập, Sửa chấm công, Kiểm kê).

### Đợt 3 — Kỹ thuật viên (`KTV01–KTV03`) & Lễ tân (`LT01–LT08`)
- **KTV**: 3 tab `Hiện tại / Đã hoàn thành / Sắp tới` (`LuotVu.png`), Chi tiết 3 trạng thái + nút liên hệ Lễ tân, **tuyệt đối không có nút tự hoàn thành** (`chitietluotphucvu.png`).
- **Lễ tân**:
  - Tab `Đặt lịch` 3 phần `Dịch vụ` (`dichvu.png` + `LT03` Combo & Liệu trình nhiều buổi), `Lịch hẹn` (`lichhen.png` + `LT04` Khách đến/Trễ 15p/Không đến 30p/Đổi-Hủy + `LT05` Lễ tân ghi bắt đầu & hoàn thành thay KTV + `LT08` Chuyển ngoại lệ cho Quản lý), `Bill` (`bill.png` thu tiền/trừ cọc/in phiếu/xóa bill có lý do ngay không cần duyệt trước) và `Phiếu chốt ca` (`phieuchotca.png` đủ 3 phần cuộn + chi tiết chi/bàn giao + modal xác nhận chốt ca bất biến).

### Đợt 4 — Chủ Spa (`CS01–CS06` — 16 ảnh)
- **Doanh thu (`doanhthuchinhanh.png`, `doanhthutheodichvu.png`)**: Phân tích 2 chiều `Chi nhánh → Dịch vụ` và `Dịch vụ → Chi nhánh` dùng cùng tập bill hợp lệ, phân bổ giảm giá theo tỷ trọng + xử lý đồng lẻ khớp tổng tuyệt đối, drill-down về `Bill` nguồn.
- **Cần duyệt (`duyetnhap.png`, `duyetnhansu.png`, `cankiemtra.png`, `LS.png`)**:
  - `Chờ duyệt`: Duyệt/Từ chối (có lý do) đề nghị nhập kho (không tăng tồn) & đề xuất lương/chính sách (chỉ áp dụng từ ngày hiệu lực).
  - `Cần kiểm tra`: Hậu kiểm bill đã xóa (`Xem bill gốc / thay thế / phiếu chốt ca` → bấm `OK · Lý do hợp lệ` độc lập, không duyệt/từ chối xóa).
  - `Lịch sử`: Lọc đa chi nhánh + khoảng ngày + chi tiết timeline.
- **Quản lý toàn hệ thống (`quanly.png` + 9 ảnh con)**: Chi nhánh & phòng/giường, Dịch vụ & lịch sử giá, Khách hàng/VIP/Thành viên, Nhân sự toàn spa (2 màn), Kho & Phiếu nhập, Tài chính & Thuế (3 tab), Nhật ký quản lý đa chi nhánh (2 màn).

### Đợt 5 — Ứng dụng Khách hàng (`KH01–KH04`)
- Khám phá & tìm kiếm dịch vụ không dấu/có dấu (`KH01`), Đặt dịch vụ lẻ + mô phỏng giữ chỗ 10 phút & cọc 30% (`KH02`), Đặt Combo & chuỗi liệu trình nhiều buổi (`KH03`), Lịch của tôi + Đổi lịch + Hủy lịch mốc 2 giờ (80%/0%/100%) + Theo dõi hoàn tiền (`KH04`).

### Đợt 6 — Kiểm thử chéo & Bàn giao
- Chạy kịch bản liên thông 5 vai trò:
  1. Quản lý gửi đề xuất lương/nhập kho → Chủ Spa duyệt → Lịch sử & Phiếu nhập tăng tồn.
  2. Lễ tân xóa bill → Chủ Spa `Cần kiểm tra` & Quản lý `Nhật ký` xác nhận độc lập → Đối soát & Doanh thu (`0đ` doanh thu, giữ tiền chờ đối soát).
  3. Quản lý sửa công / duyệt tăng ca → Bảng công & Kỳ lương nhân viên cập nhật ngay.
  4. Khách đặt lịch cọc 30% → Lễ tân tiếp nhận, ghi hoàn thành thay KTV → Bill & Chốt ca.
- Đảm bảo `dart analyze lib test` = **0 issues**, `flutter test` = **100% pass**, không còn bất kỳ placeholder nào.
