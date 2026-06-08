using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using TaoAPI.Models;
// using StudentLifeAPI.Models; 

namespace StudentLifeAPI.Controllers
{
    [Route("api/[controller]")]
    [ApiController]
    public class DiemController : ControllerBase
    {
        private readonly StudentLifeDbContext _context; // Đổi tên cho khớp với DbContext máy bạn

        public DiemController(StudentLifeDbContext context)
        {
            _context = context;
        }

        // GET: api/Diem/sinhvien/SV001
        [HttpGet("sinhvien/{maSV}")]
        public async Task<IActionResult> GetDiemSinhVien(string maSV)
        {
            var danhSachDiem = await (from d in _context.DiemMonHocs
                                      join m in _context.MonHocs on d.MaMonHoc equals m.MaMonHoc
                                      where d.MaSv == maSV
                                      select new
                                      {
                                          MaMonHoc = d.MaMonHoc,
                                          TenMonHoc = m.TenMonHoc,
                                          SoTinChi = m.SoTinChi,
                                          HocKy = d.HocKy,
                                          DiemQuaTrinh = d.DiemQuaTrinh ?? 0,
                                          DiemThi = d.DiemThi ?? 0,
                                          // Tự động tính Điểm Tổng Kết (Quá trình 30%, Thi 70%)
                                          DiemTongKet = (d.DiemQuaTrinh ?? 0) * 0.3m + (d.DiemThi ?? 0) * 0.7m
                                      }).ToListAsync();

            if (!danhSachDiem.Any())
            {
                return NotFound(new { message = "Chưa có dữ liệu điểm số." });
            }

            return Ok(danhSachDiem);
        }
    }
}