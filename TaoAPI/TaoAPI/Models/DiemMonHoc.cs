using System;
using System.Collections.Generic;

namespace TaoAPI.Models;

public partial class DiemMonHoc
{
    public int Id { get; set; }

    public string MaSv { get; set; } = null!;

    public string MaMonHoc { get; set; } = null!;

    public string HocKy { get; set; } = null!;

    public decimal? DiemQuaTrinh { get; set; }

    public decimal? DiemThi { get; set; }

    public virtual MonHoc MaMonHocNavigation { get; set; } = null!;

    public virtual SinhVien MaSvNavigation { get; set; } = null!;
}
