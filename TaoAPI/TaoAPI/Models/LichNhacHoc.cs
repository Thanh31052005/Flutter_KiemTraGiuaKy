using System;
using System.Collections.Generic;

namespace TaoAPI.Models;

public partial class LichNhacHoc
{
    public int IdNhacHoc { get; set; }

    public string MaSv { get; set; } = null!;

    public string MaMonHoc { get; set; } = null!;

    public TimeOnly ThoiGianNhac { get; set; }

    public bool? TrangThai { get; set; }

    public virtual MonHoc MaMonHocNavigation { get; set; } = null!;

    public virtual SinhVien MaSvNavigation { get; set; } = null!;
}
