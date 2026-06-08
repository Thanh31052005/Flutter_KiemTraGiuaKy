using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
// using StudentLifeAPI.Models; // Mở comment dòng này và đổi thành tên Project của bạn

namespace StudentLifeAPI.Controllers // Sửa thành tên Project của bạn
{
    [Route("api/[controller]")]
    [ApiController]
    public class MonHocController : ControllerBase
    {
        private readonly StudentLifeDbContext _context; // Đổi tên Context cho khớp

        public MonHocController(StudentLifeDbContext context)
        {
            _context = context;
        }

        // 1. GET: Hiển thị danh sách
        [HttpGet("sinhvien/{maSV}")]
        public async Task<ActionResult<IEnumerable<MonHoc>>> GetMonHocCuaSinhVien(string maSV)
        {
            var danhSach = await (from m in _context.MonHocs
                                  join d in _context.DiemMonHocs on m.MaMonHoc equals d.MaMonHoc
                                  where d.MaSv == maSV
                                  select m).Distinct().ToListAsync();
            return Ok(danhSach);
        }

        // 2. POST: Thêm mới (ĐÃ SỬA LỖI 500)
        [HttpPost("{maSV}")]
        public async Task<IActionResult> AddMonHoc(string maSV, [FromBody] MonHoc monHoc)
        {
            if (await _context.MonHocs.AnyAsync(m => m.MaMonHoc == monHoc.MaMonHoc))
                return BadRequest(new { message = "Mã môn học đã tồn tại!" });

            try
            {
                _context.MonHocs.Add(monHoc);
                await _context.SaveChangesAsync();

                // ĐIỂM MẤU CHỐT SỬA LỖI 500: Truyền Học kỳ vào vì CSDL bắt buộc NOT NULL
                _context.DiemMonHocs.Add(new DiemMonHoc { 
                    MaSv = maSV, 
                    MaMonHoc = monHoc.MaMonHoc,
                    HocKy = "2025.1" // Bắt buộc phải có
                });
                await _context.SaveChangesAsync();

                return Ok(new { message = "Thêm thành công" });
            }
            catch (Exception ex)
            {
                // Lấy lỗi chi tiết từ Entity Framework để dễ debug
                return StatusCode(500, new { message = ex.InnerException?.Message ?? ex.Message });
            }
        }

        // 3. PUT: Sửa thông tin (LongPress)
        [HttpPut("{maMonHoc}")]
        public async Task<IActionResult> UpdateMonHoc(string maMonHoc, [FromBody] MonHoc monHoc)
        {
            if (maMonHoc != monHoc.MaMonHoc) return BadRequest(new { message = "Mã không khớp!" });
            _context.Entry(monHoc).State = EntityState.Modified;
            await _context.SaveChangesAsync();
            return Ok(new { message = "Cập nhật thành công" });
        }

        // 4. DELETE: Xóa môn học (LongPress)
        [HttpDelete("{maMonHoc}/{maSV}")]
        public async Task<IActionResult> DeleteMonHoc(string maMonHoc, string maSV)
        {
            var diem = await _context.DiemMonHocs.FirstOrDefaultAsync(d => d.MaMonHoc == maMonHoc && d.MaSv == maSV);
            if (diem != null)
            {
                _context.DiemMonHocs.Remove(diem);
                await _context.SaveChangesAsync();
            }
            return Ok(new { message = "Xóa thành công" });
        }
    }
}