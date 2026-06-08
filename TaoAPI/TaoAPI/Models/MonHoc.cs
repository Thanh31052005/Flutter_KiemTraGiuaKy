using System;
using System.Collections.Generic;

namespace TaoAPI.Models;

public partial class MonHoc
{
    public string MaMonHoc { get; set; } = null!;

    public string TenMonHoc { get; set; } = null!;

    public int SoTinChi { get; set; }

    public string? PhongHoc { get; set; }

    public int? Thu { get; set; }

    public TimeOnly? GioBatDau { get; set; }

    public TimeOnly? GioKetThuc { get; set; }

    public decimal? ViTriLopLat { get; set; }

    public decimal? ViTriLopLng { get; set; }

    public virtual ICollection<DiemMonHoc> DiemMonHocs { get; set; } = new List<DiemMonHoc>();

    public virtual ICollection<LichNhacHoc> LichNhacHocs { get; set; } = new List<LichNhacHoc>();
}
