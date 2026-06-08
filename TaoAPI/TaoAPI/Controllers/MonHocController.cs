using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using TaoAPI.Models;
// using StudentLifeAPI.Models; // Bỏ comment dòng này và sửa thành tên Project của bạn

namespace StudentLifeAPI.Controllers // Sửa thành tên Project của bạn
{
    [Route("api/[controller]")]
    [ApiController]
    public class MonHocController : ControllerBase
    {
        private readonly StudentLifeDbContext _context; // Đổi tên Context cho khớp với máy bạn

        public MonHocController(StudentLifeDbContext context)
        {
            _context = context;
        }

        // 1. GET: Danh sách môn học của sinh viên
        [HttpGet("sinhvien/{maSV}")]
        public async Task<ActionResult<IEnumerable<MonHoc>>> GetMonHocCuaSinhVien(string maSV)
        {
            var danhSach = await (from m in _context.MonHocs
                                  join d in _context.DiemMonHocs on m.MaMonHoc equals d.MaMonHoc
                                  where d.MaSv == maSV
                                  select m).Distinct().ToListAsync();
            return Ok(danhSach);
        }

        // 2. POST: Thêm môn học mới
        [HttpPost("{maSV}")]
        public async Task<IActionResult> AddMonHoc(string maSV, [FromBody] MonHoc monHoc)
        {
            if (await _context.MonHocs.AnyAsync(m => m.MaMonHoc == monHoc.MaMonHoc))
                return BadRequest(new { message = "Mã môn học đã tồn tại!" });

            try
            {
                _context.MonHocs.Add(monHoc);
                await _context.SaveChangesAsync();

                _context.DiemMonHocs.Add(new DiemMonHoc { MaSv = maSV, MaMonHoc = monHoc.MaMonHoc });
                await _context.SaveChangesAsync();

                return Ok(new { message = "Thêm thành công" });
            }
            catch (Exception ex)
            {
                return StatusCode(500, new { message = "Lỗi hệ thống: " + ex.Message });
            }
        }

        // 3. PUT: Sửa thông tin môn học
        [HttpPut("{maMonHoc}")]
        public async Task<IActionResult> UpdateMonHoc(string maMonHoc, [FromBody] MonHoc monHoc)
        {
            if (maMonHoc != monHoc.MaMonHoc) return BadRequest(new { message = "Mã không khớp!" });

            _context.Entry(monHoc).State = EntityState.Modified;
            await _context.SaveChangesAsync();
            return Ok(new { message = "Cập nhật thành công" });
        }

        // 4. DELETE: Xóa môn học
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