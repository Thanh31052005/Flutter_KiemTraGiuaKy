using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using TaoAPI.Models;
// using StudentLifeAPI.Models;

namespace StudentLifeAPI.Controllers
{
    [Route("api/[controller]")]
    [ApiController]
    public class LichNhacHocController : ControllerBase
    {
        private readonly StudentLifeDbContext _context;

        public LichNhacHocController(StudentLifeDbContext context)
        {
            _context = context;
        }

        // GET: api/LichNhacHoc/trangthai/SV001/MH001 (Lấy trạng thái bật/tắt nhắc nhở)
        [HttpGet("trangthai/{maSV}/{maMonHoc}")]
        public async Task<IActionResult> GetTrangThaiNhac(string maSV, string maMonHoc)
        {
            var lich = await _context.LichNhacHocs
                .FirstOrDefaultAsync(l => l.MaSv == maSV && l.MaMonHoc == maMonHoc);

            if (lich == null) return Ok(new { trangThai = false });
            return Ok(new { trangThai = lich.TrangThai ?? false });
        }

        // POST: api/LichNhacHoc/capnhat (Bật hoặc Tắt nhắc nhở)
        [HttpPost("capnhat")]
        public async Task<IActionResult> CapNhatLichNhac([FromBody] DynamicLichNhac req)
        {
            var lich = await _context.LichNhacHocs
                .FirstOrDefaultAsync(l => l.MaSv == req.MaSV && l.MaMonHoc == req.MaMonHoc);

            if (lich == null)
            {
                // Nếu chưa có lịch nhắc, tiến hành tạo mới
                var newLich = new LichNhacHoc
                {
                    MaSv = req.MaSV,
                    MaMonHoc = req.MaMonHoc,
                    ThoiGianNhac = TimeOnly.Parse("07:15:00"), // Hẹn giờ mẫu trước giờ học 15p
                    TrangThai = req.TrangThai
                };
                _context.LichNhacHocs.Add(newLich);
            }
            else
            {
                // Nếu đã có, cập nhật trạng thái bật/tắt
                lich.TrangThai = req.TrangThai;
            }

            await _context.SaveChangesAsync();
            return Ok(new { message = "Cập nhật trạng thái nhắc học thành công" });
        }
    }

    // Lớp DTO nhận dữ liệu từ Flutter gửi lên
    public class DynamicLichNhac
    {
        public string MaSV { get; set; } = null!;
        public string MaMonHoc { get; set; } = null!;
        public bool TrangThai { get; set; }
    }
}