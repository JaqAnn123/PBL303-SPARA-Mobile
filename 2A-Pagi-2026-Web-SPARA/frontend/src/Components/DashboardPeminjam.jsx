import React, { useEffect, useState } from "react";
import { useNavigate } from "react-router-dom";
import AktivitasTerbaru from "./AktivitasTerbaru";
import { Icon } from "@iconify/react";
import axiosClient from "../axios";

const DashboardPeminjam = ({ isPic = false }) => {
  const navigate = useNavigate();
  const [peminjaman, setPeminjaman] = useState([]);
  const [stats, setStats] = useState({ total_alat: 0, total_ruangan: 0, alat_dipinjam: 0, ruangan_dipinjam: 0, perlu_disetujui: 0 });
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState("");

  useEffect(() => {
    Promise.all([
      axiosClient.get("/peminjaman"),
      axiosClient.get("/dashboard-stats"),
    ])
      .then(([peminjamanRes, statsRes]) => {
        setPeminjaman(peminjamanRes.data.peminjaman || []);
        setStats(statsRes.data);
      })
      .catch((err) => {
        console.error("Gagal mengambil data dashboard:", err);
        setError("Gagal memuat data dashboard. Silakan coba lagi.");
      })
      .finally(() => {
        setLoading(false);
      });
  }, []);

  const getStatusStyle = (status) => {
    switch (status) {
      case "approved":
        return { bg: "bg-[#8BB166]", label: "DISETUJUI" };
      case "rejected":
        return { bg: "bg-[#B16666]", label: "DITOLAK" };
      case "cancelled":
        return { bg: "bg-[#F2A31A]", label: "DIBATALKAN" };
      default:
        return { bg: "bg-[#999999]", label: "MENUNGGU" };
    }
  };

  const formatTanggal = (tanggal) => {
    return new Date(tanggal).toLocaleDateString("id-ID", {
      day: "numeric",
      month: "long",
      year: "numeric",
    });
  };

  return (
    <>
      <h1 className="text-[#1B4F4A] text-[36px] font-extrabold">
        Halaman Dasbor
      </h1>
      <h1 className={`${isPic ? "text-[#757575]" : "text-[#757575]"} text-[20px] font-normal`}>
        Lihat ringkasan data secara keseluruhan dalam aplikasi
      </h1>

      {/* Stats Cards */}
      <div className="grid lg:grid-cols-3 grid-rows-3 lg:grid-rows-1 mt-8 gap-12">
        <div className={`bg-gradient-to-r relative h-[140px] ${isPic ? "from-[#1B4F4A] to-[#20A99A]" : "from-[#1B4F4A] to-[#20A99A]"} p-4 rounded-2xl shadow`}>
          <Icon
            icon="mingcute:projector-line"
            className={`absolute -top-4 -right-0 ${isPic ? "text-white/15" : "text-white/15"} z-0`}
            width="160"
          />
          <div className="relative z-10">
            <h3 className="text-white text-[18px] font-bold">
              TOTAL PERALATAN
            </h3>
            <h1 className="text-white text-[64px] font-extrabold leading-none mt-2">
              {loading ? "..." : error ? "—" : stats.total_alat}
            </h1>
            <h1 className="text-white/90 text-[14px] italic font-thin text-end leading-none">
              {loading ? "..." : error ? "—" : stats.alat_dipinjam} Dalam peminjaman
            </h1>
          </div>
        </div>

        <div className={`bg-gradient-to-b relative h-[140px] ${isPic ? "from-[#1b4f4a] to-[#064b45]" : "from-[#1B4F4A] to-[#20A99A]"} p-4 rounded-2xl shadow`}>
          <Icon
            icon="ph:door-open-bold"
            className={`absolute -top-2 -right-0 ${isPic ? "text-[#20a99a]/40" : "text-white/15"} z-0`}
            width="160"
          />
          <div className="relative z-10">
            <h3 className="text-white text-[18px] font-bold">
              TOTAL RUANGAN
            </h3>
            <h1 className="text-white text-[64px] font-extrabold leading-none mt-2">
              {loading ? "..." : error ? "—" : stats.total_ruangan}
            </h1>
            <h1 className="text-white/90 text-[14px] italic font-thin text-end leading-none">
              {loading ? "..." : error ? "—" : stats.ruangan_dipinjam} Dalam peminjaman
            </h1>
          </div>
        </div>

        <div className={`bg-gradient-to-l relative h-[140px] ${isPic ? "from-[#126a64] to-[#1b4f4a]" : "from-[#1B4F4A] to-[#20A99A]"} p-4 rounded-2xl shadow`}>
          <Icon
            icon="streamline-ultimate:task-list-approve-bold"
            className={`absolute top-1 right-2 ${isPic ? "text-[#20a99a]/40" : "text-white/15"} z-0`}
            width="130"
          />
          <div className="relative z-10">
            <h3 className="text-white text-[18px] font-bold">
              PERLU DISETUJUI
            </h3>
            <h1 className="text-white text-[64px] font-extrabold leading-none mt-2">
              {loading ? "..." : error ? "—" : stats.perlu_disetujui}
            </h1>
            <h1 className="text-white/90 text-[14px] italic font-thin text-end leading-none">
              Menunggu Disetujui
            </h1>
          </div>
        </div>
      </div>

      {/* Bottom Section */}
      <div className="grid lg:grid-cols-[3fr_2fr] grid-cols-1 gap-6 mt-8">
        <div className={`${isPic ? "bg-white" : "bg-white"} p-4 rounded-2xl shadow-sm border border-[#E6E0D4]`}>
          <div className="relative z-10">
            <div className="flex items-start justify-between gap-4 pt-2 px-2">
              <div>
                <h3 className={`${isPic ? "text-[#064b45]" : "text-[#1B4F4A]"} text-[24px] font-bold`}>
                  Peminjaman yang Diajukan
                </h3>
                <h2 className={`${isPic ? "text-[#64837e]" : "text-[#757575]"} text-[14px] font-normal`}>
                  Beberapa peminjaman yang baru-baru ini diajukan
                </h2>
              </div>
              
              <button
                onClick={() => navigate("/riwayat")}
                className="shrink-0 whitespace-nowrap border-2 border-[#126A64] text-[#126A64] px-4 py-1 rounded-xl font-semibold hover:bg-[#126A64] hover:text-white transition duration-300"
              >
                Lihat Semua
              </button>
            </div>

            <div className={`custom-scroll ${isPic ? "bg-white" : "bg-white"} relative p-4 rounded-2xl mt-4 max-h-[324px] overflow-y-auto pr-3 space-y-3`}>
              {loading ? (
                <p className="text-center text-[#757575] py-8">Memuat data...</p>
              ) : error ? (
                <p className="text-center text-red-600 py-8">{error}</p>
              ) : peminjaman.length === 0 ? (
                <p className="text-center text-[#757575] py-8">Belum ada peminjaman.</p>
              ) : (
                peminjaman.map((item) => {
                  const { bg, label } = getStatusStyle(item.approval_status);
                  const isAlat = item.equipment_id !== null && item.room_id === null;

                  return (
                    <div
                      key={item.loan_id}
                      className="flex items-start justify-between p-3 rounded-xl bg-[#f3f8f6] shadow-sm"
                    >
                      <div className="flex items-center gap-4">
                        <div className={`${isPic ? "bg-[#126A64]" : "bg-[#126A64]"} text-white p-2 rounded-lg`}>
                          <Icon
                            icon={isAlat ? "la:tools" : "ph:door-open-bold"}
                            width="28"
                          />
                        </div>
                        <div>
                          <h4 className="font-semibold text-[#1b4f4a]">
                            {item.room || item.equipment || "-"}
                          </h4>
                          <p className="text-[12px] text-[#606060]">
                            PIC: {item.pic ?? "-"}
                          </p>
                          <p className="text-[12px] text-[#606060] mt-1">
                            {item.activity_name}
                          </p>
                          <p className="text-[12px] text-[#606060]">
                            {formatTanggal(item.activity_date)} · {item.start_time?.slice(0, 5)} - {item.end_time?.slice(0, 5)}
                          </p>
                        </div>
                      </div>
                      <span className={`${bg} text-white px-3 py-1 rounded-full text-xs font-semibold min-w-[90px] text-center`}>
                        {label}
                      </span>
                    </div>
                  );
                })
              )}
            </div>
          </div>
        </div>

        <AktivitasTerbaru isPic={isPic} />
      </div>
    </>
  );
};

export default DashboardPeminjam;
