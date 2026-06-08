using System;
using System.Collections.Generic;

namespace TaoAPI.Models;

public partial class SinhVien
{
    public string MaSv { get; set; } = null!;

    public string HoTen { get; set; } = null!;

    public string Lop { get; set; } = null!;

    public string? ChuyenNganh { get; set; }

    public string? HinhAnh { get; set; }

    public decimal? NhaRiengLat { get; set; }

    public decimal? NhaRiengLng { get; set; }

    public virtual ICollection<DiemMonHoc> DiemMonHocs { get; set; } = new List<DiemMonHoc>();

    public virtual ICollection<LichNhacHoc> LichNhacHocs { get; set; } = new List<LichNhacHoc>();
}
