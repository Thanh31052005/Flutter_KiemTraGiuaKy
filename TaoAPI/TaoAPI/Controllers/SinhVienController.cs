using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using TaoAPI.Models;
// Nhớ using thư mục Models của bạn (ví dụ: using StudentLifeAPI.Models;)

namespace StudentLifeAPI.Controllers
{
    [Route("api/[controller]")]
    [ApiController]
    public class SinhVienController : ControllerBase
    {
        private readonly StudentLifeDbContext _context; // Đổi tên DbContext đúng với file của bạn

        public SinhVienController(StudentLifeDbContext context)
        {
            _context = context;
        }

        // GET: api/SinhVien/SV001
        // Chức năng: Kiểm tra đăng nhập
        [HttpGet("{maSV}")]
        public async Task<ActionResult<SinhVien>> Login(string maSV)
        {
            // Tìm sinh viên trong CSDL khớp với mã truyền vào
            var sinhVien = await _context.SinhViens.FirstOrDefaultAsync(s => s.MaSv == maSV);

            if (sinhVien == null)
            {
                // Trả về lỗi 404 nếu không tìm thấy
                return NotFound(new { message = "Mã sinh viên không hợp lệ, vui lòng kiểm tra lại!" });
            }

            // Trả về dữ liệu sinh viên (HTTP 200)
            return Ok(sinhVien);
        }
    }
}