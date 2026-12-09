import React, { useState, useEffect } from "react";
import logo2 from "../Pages/Assets/logo2.png";
import logoGelap from "../assets/logo_gelap.png";
import { Icon } from "@iconify/react";
import { useStateContext } from "../Contexts/context.jsx";
import axiosClient from "../axios";
import { useNavigate } from "react-router-dom";
import ModalProfile from "../Components/ModalProfile";

const menuByRole = {
  mahasiswa: [
    { icon: "mdi:view-dashboard", label: "Dashboard", href: "/dashboard" },
    {
      icon: "octicon:checklist-16",
      label: "Peminjaman Ruangan",
      href: "/pengajuan-ruangan",
    },
    {
      icon: "material-symbols:monitor-outline",
      label: "Peminjaman Peralatan",
      href: "/peminjaman-peralatan",
    },
    { icon: "material-symbols:history", label: "Riwayat", href: "/riwayat" },
    { icon: "mdi:calendar-month", label: "Kalender", href: "/kalender" },
  ],
  pic: [
    { icon: "mdi:view-dashboard", label: "Dashboard", href: "/dashboard" },
    {
      icon: "octicon:checklist-16",
      label: "Peminjaman Ruangan",
      href: "/pengajuan-ruangan",
    },
    {
      icon: "material-symbols:monitor-outline",
      label: "Peminjaman Peralatan",
      href: "/peminjaman-peralatan",
    },
    { icon: "material-symbols:history", label: "Riwayat", href: "/riwayat" },
    { icon: "mdi:calendar-month", label: "Kalender", href: "/kalender" },
    {
      icon: "material-symbols:meeting-room-outline",
      label: "Kelola Ruangan",
      href: "/kelola-ruangan",
    },
    {
      icon: "material-symbols:devices-outline",
      label: "Kelola Peralatan",
      href: "/kelola-peralatan",
    },
    {
      icon: "material-symbols:check-circle-outline",
      label: "Persetujuan",
      href: "/persetujuan-peminjaman",
    },
  ],
  admin: [
    { icon: "mdi:view-dashboard", label: "Dashboard", href: "/dashboard" },
    {
      icon: "material-symbols:devices-outline",
      label: "Kelola Alat",
      href: "/kelola-peralatan",
    },
    {
      icon: "material-symbols:meeting-room-outline",
      label: "Kelola Ruangan",
      href: "/kelola-ruangan",
    },
    {
      icon: "mdi:calendar-month",
      label: "Kalender",
      href: "/kalender-peminjaman",
    },
    {
      icon: "octicon:checklist-16",
      label: "Peminjaman",
      href: "/peminjaman-kepala",
    },
    {
      icon: "mdi:bookmark-plus-outline",
      label: "Booking Langsung",
      href: "/admin/peminjaman",
    },
    {
      icon: "material-symbols:check-circle-outline",
      label: "Persetujuan",
      href: "/persetujuan-peminjaman",
    },
  ],
  lecturer: [
    { icon: "mdi:view-dashboard", label: "Dashboard", href: "/dashboard" },
    {
      icon: "octicon:checklist-16",
      label: "Peminjaman Ruangan",
      href: "/pengajuan-ruangan",
    },
    {
      icon: "material-symbols:monitor-outline",
      label: "Peminjaman Peralatan",
      href: "/peminjaman-peralatan",
    },
    { icon: "material-symbols:history", label: "Riwayat", href: "/riwayat" },
    { icon: "mdi:calendar-month", label: "Kalender", href: "/kalender" },
    {
      icon: "material-symbols:check-circle-outline",
      label: "Persetujuan",
      href: "/persetujuan-peminjaman",
    },
  ],
  kepala: [
    { icon: "mdi:view-dashboard", label: "Dashboard", href: "/dashboard" },
    {
      icon: "octicon:checklist-16",
      label: "Peminjaman",
      href: "/peminjaman-kepala",
    },
    {
      icon: "mdi:calendar-month",
      label: "Kalender",
      href: "/kalender-peminjaman",
    },
    {
      icon: "mdi:account-cog-outline",
      label: "Kelola Admin",
      href: "/kelola-admin",
    },
  ],
  loading: [{ label: "loading" }],
};

const roleAliases = {
  student: "mahasiswa",
  head: "kepala",
};

const Sidebar = ({ tealTheme: tealThemeOverride, greenTheme: greenThemeOverride } = {}) => {
  const { currentUser, setCurrentUser, setToken } = useStateContext();
  const navigate = useNavigate();
  const [showLogoutModal, setShowLogoutModal] = useState(false);
  const [isOpen, setIsOpen] = useState(false);
  const [showProfileModal, setShowProfileModal] = useState(false);

  const backendRole = currentUser?.role?.toLowerCase();
  const role = roleAliases[backendRole] || backendRole || "loading";
  const tealTheme =
    tealThemeOverride ?? (role === "admin" || role === "kepala");
  const greenTheme = greenThemeOverride ?? role === "pic";
  const menus = menuByRole[role] || menuByRole["loading"];
  const currentPath = window.location.pathname;
const sidebarColors = tealTheme
    ? {
        background: "bg-[#1B4F4A]",
        hover: "hover:bg-[#1B4F4A]",
        profile: "bg-[#126A6455]",
        profileHover: "hover:bg-[#164844]",
        profileTextHover: "group-hover:text-[#E8FFF9]",
        active: "bg-[#126A64] hover:bg-[#1B4F4A] font-bold",
        menuText: "text-[#E8FFF9]",
        badge: "bg-[#126A64] text-[#E8FFF9]",
        avatarBorder: "border-[#1B4F4A]",
      }
    : {
        background: "bg-[#126A64]",
        hover: "hover:bg-[#1B4F4A]",
        profile: "bg-[#061917]/35",
        profileHover: "hover:bg-[#126A64]",
        profileTextHover: "group-hover:text-[#E6FAF7]",
        active: "bg-[#126A64] hover:bg-[#1B4F4A] font-bold",
        menuText: "text-[#E6FAF7]",
        badge: "bg-[#126A64] text-[#E6FAF7]",
        avatarBorder: "border-[#126A64]",
      };

  // Tutup sidebar saat resize ke desktop
  useEffect(() => {
    const handleResize = () => {
      if (window.innerWidth >= 1024) setIsOpen(false);
    };
    window.addEventListener("resize", handleResize);
    return () => window.removeEventListener("resize", handleResize);
  }, []);

  const handleLogoutClick = (e) => {
    if (e && e.preventDefault) e.preventDefault();
    setShowLogoutModal(true);
  };

  const confirmLogout = () => {
    axiosClient
      .post("/logout")
      .then(() => {
        setToken(null);
        setCurrentUser(null);
        navigate("/login");
      })
      .catch((error) => {
        console.error("Gagal keluar dari aplikasi:", error.response?.data ?? error);
      });
    setShowLogoutModal(false);
  };

  const cancelLogout = () => {
    setShowLogoutModal(false);
  };

  // Konten sidebar — dipakai ulang untuk desktop & mobile drawer
  const renderSidebarContent = () => (
    <div className="flex flex-col h-full px-3">
      {/* Header / Logo */}
      <div className="flex flex-row items-center justify-between pt-3 pb-2">
        <div className="flex flex-row items-center">
          {tealTheme ? (
            <div className="w-[76px] h-[48px] rounded-lg overflow-hidden">
              <img src={logoGelap} className="w-full h-full object-cover scale-[1.22]" alt="Logo SPARA" />
            </div>
          ) : (
            <img src={logo2} className="w-[88px]" alt="Logo" />
          )}
          <div>
            <h1 className="text-xl font-bold">SPARA</h1>
            <h3 className="text-[#B1B1B1] text-[12px]">
              Politeknik Negeri Batam
            </h3>
          </div>
        </div>
        {/* Tombol tutup — hanya tampil di mobile */}
        <button
          className={`lg:hidden p-1 rounded-md ${sidebarColors.hover} transition-colors`}
          onClick={() => setIsOpen(false)}
          aria-label="Tutup menu"
        >
          <Icon icon="mdi:close" width="26" />
        </button>
      </div>

      <div className="w-full h-[1px] bg-white/20" />

      {/* ── Profile Card (di bawah logo, di atas menu) ── */}
      <div
        onClick={() => { setShowProfileModal(true); setIsOpen(false); }}
        className={`mx-1 mt-3 flex flex-row items-center gap-3 p-3 rounded-xl cursor-pointer
                   transition-all duration-200 ${sidebarColors.profileHover} ${sidebarColors.profile}
                   border border-white/10 group`}
      >
        {/* Avatar */}
        <div className="relative shrink-0">
          <div className="w-11 h-11 rounded-full ring-2 ring-white/30 bg-gray-200 flex items-center justify-center overflow-hidden">
            {currentUser?.profile_picture ? (
              <img
                src={currentUser.profile_picture}
                alt="Profil"
                className="w-full h-full rounded-full object-cover"
              />
            ) : (
              <Icon icon="fa6-solid:user" className="text-[#1B4F4A]" width="16" />
            )}
          </div>
          {/* Online dot */}
          <span
            className={`absolute bottom-0 right-0 w-3 h-3 bg-[#4CAF50] border-2 ${sidebarColors.avatarBorder} rounded-full`}
          />
        </div>

        {/* Info */}
        <div className="flex-1 min-w-0">
          <h1 className={`text-[14px] font-semibold truncate text-white leading-tight ${sidebarColors.profileTextHover} transition-colors`}>
            {currentUser?.name || "Nama Pengguna"}
          </h1>
          <span
            className={`inline-block mt-0.5 ${sidebarColors.badge} text-[10px] font-semibold px-2 py-0.5 rounded-full capitalize`}
          >
            {role === "pic" ? "PIC" : role}
          </span>
        </div>

        <Icon icon="mdi:chevron-right" width="16" className="text-white/40 shrink-0 group-hover:text-white/70 transition-colors" />
      </div>

      <div className="w-full h-[1px] bg-white/20 mt-3" />

      {/* Menu Items */}
      <div className="flex flex-col gap-1 mt-2">
        {menus.map((menu) => {
          const isActive = currentPath === menu.href;
          return (
            <a
              key={menu.href + menu.label}
              href={menu.href}
              onClick={() => setIsOpen(false)}
              className={`flex flex-row gap-3 items-center p-4 rounded-lg ${sidebarColors.menuText} transition-colors
                ${isActive ? sidebarColors.active : sidebarColors.hover}`}
            >
              <Icon icon={menu.icon} width="28" height="28" />
              <span className="text-[18px] font-semibold">{menu.label}</span>
            </a>
          );
        })}
      </div>

      {/* Logout — tetap di bawah */}
      <div className="mt-auto mb-5 px-1">
        <button
          onClick={handleLogoutClick}
          className={`flex items-center justify-center gap-2 w-full py-2.5 rounded-xl border border-white/15
                     text-white/70 text-[13px] font-medium
                     ${tealTheme ? "hover:bg-[#126a64] hover:text-white hover:border-[#20a99a]" : "hover:bg-[#FF5252]/25 hover:text-white hover:border-[#FF5252]/50"} transition-all duration-200`}
        >
          <Icon icon="material-symbols:logout-rounded" width="18" />
          Keluar Aplikasi
        </button>
      </div>
    </div>
  );

  return (
    <>
      {/* ── DESKTOP SIDEBAR (lg ke atas) ── */}
      <div
        className={`hidden lg:flex min-w-[300px] w-[300px] h-screen fixed top-0 left-0 overflow-y-auto ${sidebarColors.background} text-white flex-col`}
      >
        {renderSidebarContent()}
      </div>

      {/* ── MOBILE: TOPBAR dengan tombol hamburger ── */}
      <div
        className={`lg:hidden fixed top-0 left-0 right-0 z-40 ${sidebarColors.background} text-white flex flex-row items-center px-4 py-2 shadow-md h-[56px]`}
      >
        <button
          onClick={() => setIsOpen(true)}
          className={`p-1 rounded-md ${sidebarColors.hover} transition-colors`}
          aria-label="Buka menu"
        >
          <Icon icon="mdi:menu" width="30" />
        </button>
        <div className="flex flex-row items-center ml-3 gap-1">
          {tealTheme ? (
            <div className="w-[44px] h-[34px] rounded-md overflow-hidden">
              <img src={logoGelap} className="w-full h-full object-cover scale-[1.22]" alt="Logo SPARA" />
            </div>
          ) : (
            <img src={logo2} className="w-[44px]" alt="Logo" />
          )}
          <div>
            <h1 className="text-[15px] font-bold leading-tight">SPARA</h1>
            <h3 className="text-[#B1B1B1] text-[9px] leading-tight">
              Politeknik Negeri Batam
            </h3>
          </div>
        </div>
      </div>

      {/* Spacer agar konten halaman tidak tertimpa topbar di mobile */}
      <div className="lg:hidden h-[56px]" />

      {/* ── MOBILE: BACKDROP ── */}
      <div
        className={`lg:hidden fixed inset-0 z-40 bg-black transition-opacity duration-300
                    ${isOpen ? "opacity-50 pointer-events-auto" : "opacity-0 pointer-events-none"}`}
        onClick={() => setIsOpen(false)}
      />

      {/* ── MOBILE: DRAWER PANEL ── */}
      <div
        className={`lg:hidden fixed top-0 left-0 z-50 h-screen w-[300px] ${sidebarColors.background} text-white overflow-y-auto
                    transform transition-transform duration-300 ease-in-out
                    ${isOpen ? "translate-x-0" : "-translate-x-full"}`}
      >
        {renderSidebarContent()}
      </div>

      {/* ── MODAL KONFIRMASI LOGOUT ── */}
      {showLogoutModal && (
        <div className="fixed inset-0 z-[60] flex items-center justify-center">
          <div
            className="absolute inset-0 bg-black opacity-50"
            onClick={cancelLogout}
          />
          <div className="relative bg-white rounded-2xl shadow-2xl p-8 w-[320px] mx-4 flex flex-col items-center gap-4 z-10">
            <div
              className={`rounded-full p-4 ${tealTheme ? "bg-[#E8F4F1]" : "bg-[#E6F4F2]"}`}
            >
              <Icon
                icon="uil:signout"
                width="40"
                color={tealTheme ? "#126A64" : "#1B4F4A"}
              />
            </div>
            <h2 className="text-[18px] font-bold text-[#202B2D] text-center">
              Konfirmasi Keluar
            </h2>
            <p className="text-[#757575] text-center text-[14px]">
              Apakah anda yakin ingin keluar dari aplikasi?
            </p>
            <div className="flex flex-row gap-3 w-full mt-2">
              <button
                onClick={cancelLogout}
                className={`flex-1 py-2 rounded-lg border font-semibold transition-colors ${
                  tealTheme
                    ? "border-[#126A64] text-[#126A64] hover:bg-[#E8F4F1]"
                    : "border-[#126A64] text-[#126A64] hover:bg-[#E6F4F2]"
                }`}
              >
                Batal
              </button>
              <button
                onClick={confirmLogout}
                className={`flex-1 py-2 rounded-lg text-white font-semibold transition-colors ${
                  tealTheme
                    ? "bg-[#126A64] hover:bg-[#0F554F]"
                    : "bg-[#126A64] hover:bg-[#6a1c32]"
                }`}
              >
                Keluar
              </button>
            </div>
          </div>
        </div>
      )}
      {showProfileModal && (
        <ModalProfile onClose={() => setShowProfileModal(false)} />
      )}
    </>
  );
};

export default Sidebar;
