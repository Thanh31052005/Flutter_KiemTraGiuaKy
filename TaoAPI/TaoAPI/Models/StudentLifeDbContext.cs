using System;
using System.Collections.Generic;
using Microsoft.EntityFrameworkCore;

namespace TaoAPI.Models;

public partial class StudentLifeDbContext : DbContext
{
    public StudentLifeDbContext()
    {
    }

    public StudentLifeDbContext(DbContextOptions<StudentLifeDbContext> options)
        : base(options)
    {
    }

    public virtual DbSet<DiemMonHoc> DiemMonHocs { get; set; }

    public virtual DbSet<LichNhacHoc> LichNhacHocs { get; set; }

    public virtual DbSet<MonHoc> MonHocs { get; set; }

    public virtual DbSet<SinhVien> SinhViens { get; set; }

    protected override void OnConfiguring(DbContextOptionsBuilder optionsBuilder)
#warning To protect potentially sensitive information in your connection string, you should move it out of source code. You can avoid scaffolding the connection string by using the Name= syntax to read it from configuration - see https://go.microsoft.com/fwlink/?linkid=2131148. For more guidance on storing connection strings, see https://go.microsoft.com/fwlink/?LinkId=723263.
        => optionsBuilder.UseSqlServer("Server=ThanhSon;Database=StudentLifeDB;User Id=sa;Password=0372877735;TrustServerCertificate=True;");

    protected override void OnModelCreating(ModelBuilder modelBuilder)
    {
        modelBuilder.Entity<DiemMonHoc>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("PK__DiemMonH__3214EC07A4718E43");

            entity.ToTable("DiemMonHoc");

            entity.Property(e => e.DiemQuaTrinh).HasColumnType("decimal(3, 1)");
            entity.Property(e => e.DiemThi).HasColumnType("decimal(3, 1)");
            entity.Property(e => e.HocKy)
                .HasMaxLength(10)
                .IsUnicode(false);
            entity.Property(e => e.MaMonHoc)
                .HasMaxLength(20)
                .IsUnicode(false);
            entity.Property(e => e.MaSv)
                .HasMaxLength(20)
                .IsUnicode(false)
                .HasColumnName("MaSV");

            entity.HasOne(d => d.MaMonHocNavigation).WithMany(p => p.DiemMonHocs)
                .HasForeignKey(d => d.MaMonHoc)
                .HasConstraintName("FK_Diem_MonHoc");

            entity.HasOne(d => d.MaSvNavigation).WithMany(p => p.DiemMonHocs)
                .HasForeignKey(d => d.MaSv)
                .HasConstraintName("FK_Diem_SinhVien");
        });

        modelBuilder.Entity<LichNhacHoc>(entity =>
        {
            entity.HasKey(e => e.IdNhacHoc).HasName("PK__LichNhac__49650FAAD7C59805");

            entity.ToTable("LichNhacHoc");

            entity.Property(e => e.MaMonHoc)
                .HasMaxLength(20)
                .IsUnicode(false);
            entity.Property(e => e.MaSv)
                .HasMaxLength(20)
                .IsUnicode(false)
                .HasColumnName("MaSV");
            entity.Property(e => e.TrangThai).HasDefaultValue(true);

            entity.HasOne(d => d.MaMonHocNavigation).WithMany(p => p.LichNhacHocs)
                .HasForeignKey(d => d.MaMonHoc)
                .HasConstraintName("FK_Nhac_MonHoc");

            entity.HasOne(d => d.MaSvNavigation).WithMany(p => p.LichNhacHocs)
                .HasForeignKey(d => d.MaSv)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK_Nhac_SinhVien");
        });

        modelBuilder.Entity<MonHoc>(entity =>
        {
            entity.HasKey(e => e.MaMonHoc).HasName("PK__MonHoc__4127737F79848463");

            entity.ToTable("MonHoc");

            entity.Property(e => e.MaMonHoc)
                .HasMaxLength(20)
                .IsUnicode(false);
            entity.Property(e => e.PhongHoc)
                .HasMaxLength(20)
                .IsUnicode(false);
            entity.Property(e => e.TenMonHoc).HasMaxLength(100);
            entity.Property(e => e.ViTriLopLat)
                .HasColumnType("decimal(10, 8)")
                .HasColumnName("ViTriLop_Lat");
            entity.Property(e => e.ViTriLopLng)
                .HasColumnType("decimal(11, 8)")
                .HasColumnName("ViTriLop_Lng");
        });

        modelBuilder.Entity<SinhVien>(entity =>
        {
            entity.HasKey(e => e.MaSv).HasName("PK__SinhVien__2725081A947D7DE2");

            entity.ToTable("SinhVien");

            entity.Property(e => e.MaSv)
                .HasMaxLength(20)
                .IsUnicode(false)
                .HasColumnName("MaSV");
            entity.Property(e => e.ChuyenNganh).HasMaxLength(100);
            entity.Property(e => e.HinhAnh).IsUnicode(false);
            entity.Property(e => e.HoTen).HasMaxLength(100);
            entity.Property(e => e.Lop)
                .HasMaxLength(20)
                .IsUnicode(false);
            entity.Property(e => e.NhaRiengLat)
                .HasColumnType("decimal(10, 8)")
                .HasColumnName("NhaRieng_Lat");
            entity.Property(e => e.NhaRiengLng)
                .HasColumnType("decimal(11, 8)")
                .HasColumnName("NhaRieng_Lng");
        });

        OnModelCreatingPartial(modelBuilder);
    }

    partial void OnModelCreatingPartial(ModelBuilder modelBuilder);
}
