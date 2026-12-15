import React, { useState, useMemo, useEffect } from "react";
import Sidebar from "../Components/Sidebar";
import { Icon } from "@iconify/react";
import ModalPengajuan from "../Components/ModalPengajuanRuangan";
import gedung_utama from '../assets/gu601.jpeg';
import axiosClient from "../axios";
import { useStateContext } from "../Contexts/context.jsx";

const ITEMS_PER_PAGE = 10;

const Dropdown = ({ label, icon, options, value, onChange, disabled, isPic = false }) => {
  const [open, setOpen] = useState(false);
  return (
    <div className="relative">
      <button
        disabled={disabled}
        onClick={() => setOpen((v) => !v)}
        className={`flex items-center gap-2 border rounded-full px-4 py-1.5 text-[13px] font-semibold transition shadow-sm ${
          disabled
            ? isPic ? "border-[#c9e2da] text-[#a4c5bb] bg-white cursor-not-allowed" : "border-[#D8E8E6] text-[#9BB5B2] bg-white cursor-not-allowed"
            : value
            ? isPic ? "border-[#126A64] text-white bg-[#126A64]" : "border-[#126A64] text-white bg-[#126A64]"
            : isPic ? "border-[#c9e2da] text-[#126A64] bg-white hover:bg-[#e8f5f1]" : "border-[#20A99A]/50 text-[#126A64] bg-white hover:bg-[#E6F4F2]"
        }`}
      >
        <Icon icon={icon} width={14} />
        {value || label}
        <Icon icon={open ? "mdi:chevron-up" : "mdi:chevron-down"} width={14} />
      </button>

      {open && (
        <div className={`absolute top-full mt-1 left-0 z-30 bg-white border ${isPic ? "border-[#c9e2da]" : "border-[#E6E0D4]"} rounded-2xl shadow-xl min-w-[180px] py-1 overflow-hidden`}>
          {value && (
            <button
              onClick={() => { onChange(null); setOpen(false); }}
              className="w-full text-left px-4 py-2 text-[12px] text-red-400 hover:bg-red-50 flex items-center gap-2"
            >
              <Icon icon="mdi:close-circle" width={13} /> Hapus filter
            </button>
          )}
          {options.map((opt) => (
            <button
              key={opt}
              onClick={() => { onChange(opt); setOpen(false); }}
              className={`w-full text-left px-4 py-2 text-[12px] ${isPic ? "hover:bg-[#e8f5f1]" : "hover:bg-[#E6F4F2]"} ${
                value === opt ? `${isPic ? "text-[#126A64]" : "text-[#126A64]"} font-bold` : "text-gray-700"
              }`}
            >
              {opt}
            </button>
          ))}
        </div>
      )}
    </div>
  );
};

const FilterKapasitas = ({ value, onChange, isPic = false }) => {
  const [open, setOpen] = useState(false);
  const [input, setInput] = useState(value ?? "");

  const handleApply = () => {
    const num = parseInt(input, 10);
    if (!isNaN(num) && num >= 0 && num <= 100) {
      onChange(num);
      setOpen(false);
    }
  };

  const handleClear = () => {
    setInput("");
    onChange(null);
    setOpen(false);
  };

  return (
    <div className="relative">
      <button
        onClick={() => setOpen((v) => !v)}
        className={`flex items-center gap-2 border rounded-full px-4 py-1.5 text-[13px] font-semibold transition shadow-sm ${
          value !== null && value !== undefined
            ? isPic ? "border-[#126A64] text-white bg-[#126A64]" : "border-[#126A64] text-white bg-[#126A64]"
            : isPic ? "border-[#c9e2da] text-[#126A64] bg-white hover:bg-[#e8f5f1]" : "border-[#20A99A]/50 text-[#126A64] bg-white hover:bg-[#E6F4F2]"
        }`}
      >
        <Icon icon="mdi:account-group" width={14} />
        {value !== null && value !== undefined ? `≥ ${value} orang` : "Kapasitas"}
        <Icon icon={open ? "mdi:chevron-up" : "mdi:chevron-down"} width={14} />
      </button>

      {open && (
        <div className={`absolute top-full mt-1 left-0 z-30 bg-white border ${isPic ? "border-[#c9e2da]" : "border-[#E6E0D4]"} rounded-2xl shadow-xl p-4 min-w-[220px]`}>
          <p className="text-[11px] text-gray-400 mb-2">
            Tampilkan ruangan dengan kapasitas minimal:
          </p>
          <div className="flex items-center gap-2 mb-1">
            <input
              type="number"
              min={0}
              max={100}
              value={input}
              onChange={(e) => setInput(e.target.value)}
              placeholder="Contoh: 65"
              className={`flex-1 border ${isPic ? "border-[#c9e2da] focus:border-[#20a99a]" : "border-[#20A99A]/40 focus:border-[#126A64]"} rounded-full px-3 py-1.5 text-[13px] outline-none text-center`}
            />
            <span className="text-[12px] text-gray-400">orang</span>
          </div>
          <p className="text-[10px] text-gray-300 mb-3">Maks. input: 100</p>
          <div className="flex gap-2">
            <button onClick={handleClear} className={`flex-1 border ${isPic ? "border-[#c9e2da] text-[#126A64] hover:bg-[#e8f5f1]" : "border-[#20A99A]/50 text-[#126A64] hover:bg-[#E6F4F2]"} text-[12px] font-semibold rounded-full py-1.5 transition`}>
              Hapus
            </button>
            <button onClick={handleApply} className={`flex-1 ${isPic ? "bg-[#126A64]" : "bg-[#126A64]"} text-white text-[12px] font-semibold rounded-full py-1.5 hover:bg-[#1B4F4A] transition`}>
              Terapkan
            </button>
          </div>
        </div>
      )}
    </div>
  );
};

const ModalDetail = ({ ruangan, onClose, onAjukan, isPic = false }) => {
  if (!ruangan) return null;
  const canApply = ruangan.status === "TERSEDIA";
  const statusStyles = {
    TERSEDIA: { bg: "bg-green-500", text: "TERSEDIA" },
    MAINTENANCE: { bg: "bg-yellow-500", text: "MAINTENANCE" },
    "TIDAK TERSEDIA": { bg: "bg-red-500", text: "TIDAK TERSEDIA" },
  };
  const s = statusStyles[ruangan.status] || statusStyles["TERSEDIA"];

  return (
    <div className="fixed inset-0 z-50 flex items-center justify-center bg-black/50" onClick={onClose}>
      <div className="bg-white rounded-2xl overflow-hidden w-[400px] max-w-[100vw] shadow-2xl" onClick={(e) => e.stopPropagation()}>
        <div className={`${isPic ? "bg-[#126A64]" : "bg-[#3D0C1F]"} p-4 flex items-start justify-between`}>
          <div>
            <h2 className="text-white font-bold text-[18px] leading-snug max-w-[270px]">{ruangan.name}</h2>
            <p className={`${isPic ? "text-[#e8fff9]" : "text-pink-300"} text-[15px] mt-0.5`}>Kode: {ruangan.kode}</p>
          </div>
          <button onClick={onClose} className="text-white bg-white/20 rounded-full w-7 h-7 flex items-center justify-center text-lg leading-none hover:bg-white/30 transition">
            ×
          </button>
        </div>

        <div className="relative h-[240px] bg-gradient-to-br from-sky-300 to-blue-500 flex items-end justify-center pb-2 overflow-hidden">
          <img
            src={ruangan.path_foto || gedung_utama}
            alt={ruangan.name}
            onError={(e) => {
              e.currentTarget.onerror = null;
              e.currentTarget.src = gedung_utama;
            }}
            className="absolute inset-0 w-full h-full object-cover"
          />
        </div>

        <div className="p-4 flex flex-col gap-2.5">
          <div>
            <span className={`${s.bg} text-white text-[10px] font-bold px-3 py-1 rounded-full`}>{s.text}</span>
          </div>

          {[
            { icon: "mdi:stairs", label: "Lantai", value: ruangan.lantai },
            { icon: "mdi:office-building", label: "Gedung", value: ruangan.gedung },
            { icon: "mdi:account-group", label: "Kapasitas", value: `${ruangan.kapasitas} orang` },
          ].map(({ icon, label, value }) => (
            <div key={label} className={`flex justify-between items-center border-b ${isPic ? "border-[#c9e2da]" : "border-[#E6E0D4]"} pb-2`}>
              <span className="flex items-center gap-1.5 text-gray-400 text-[11px]">
                <Icon icon={icon} className={isPic ? "text-[#126A64]" : "text-[#126A64]"} />
                {label}
              </span>
              <span className={`${isPic ? "text-[#064b45]" : "text-[#1B4F4A]"} text-[12px] font-semibold text-right max-w-[55%]`}>{value}</span>
            </div>
          ))}

          <div className={`flex justify-between items-start border-b ${isPic ? "border-[#c9e2da]" : "border-[#E6E0D4]"} pb-2`}>
            <span className="flex items-center gap-1.5 text-gray-400 text-[11px]">
              <Icon icon="mdi:star-check" className={isPic ? "text-[#126A64]" : "text-[#126A64]"} />
              Fasilitas
            </span>
            <div className="flex flex-wrap gap-1 justify-end max-w-[65%]">
              {ruangan.fasilitas.map((f) => (
                <span key={f} className={`${isPic ? "bg-[#e8f5f1] text-[#126A64]" : "bg-[#E6E0D4] text-[#126A64]"} text-[10px] px-2 py-0.5 rounded-full font-semibold`}>{f}</span>
              ))}
            </div>
          </div>

          <p className={`text-[11px] text-gray-500 leading-relaxed ${isPic ? "bg-[#e8f5f1]" : "bg-[#E6F4F2]"} rounded-lg p-2.5`}>{ruangan.deskripsi}</p>
        </div>

        <div className="px-4 pb-4 flex gap-2">
          <button onClick={onClose} className={`flex-1 border ${isPic ? "border-[#c9e2da] text-[#126A64] hover:bg-[#e8f5f1]" : "border-pink-300 text-[#126A64] hover:bg-[#E6F4F2]"} rounded-full py-2 text-[12px] font-bold transition`}>
            Tutup
          </button>
          <button
            disabled={!canApply}
            onClick={() => onAjukan(ruangan)}
            className={`flex-1 rounded-full py-2 text-[12px] font-bold transition ${
              canApply ? `${isPic ? "bg-gradient-to-r from-[#126A64] to-[#20a99a]" : "bg-gradient-to-r from-[#126A64] to-[#20A99A]"} text-white hover:opacity-90` : "bg-gray-200 text-gray-400 cursor-not-allowed"
            }`}
          >
            Ajukan Peminjaman
          </button>
        </div>
      </div>
    </div>
  );
};

const GedungCard = ({ ruangan, onDetail, onAjukan, isPic = false }) => {
  const { name, gedung, lantai, status } = ruangan;
  const canApply = status === "TERSEDIA";

  const statusStyles = {
    TERSEDIA: { bg: "bg-green-500", text: "TERSEDIA" },
    MAINTENANCE: { bg: "bg-yellow-500", text: "MAINTENANCE" },
    "TIDAK TERSEDIA": { bg: "bg-red-500", text: "TIDAK TERSEDIA" },
  };
  const s = statusStyles[status] || statusStyles["TERSEDIA"];

  return (
    <div className={`bg-white rounded-2xl overflow-hidden border ${isPic ? "border-[#c9e2da]" : "border-[#E6E0D4]"} shadow-[0_6px_20px_rgba(0,0,0,0.07)] flex flex-col hover:scale-[1.02] hover:shadow-xl transition duration-300`}>
      <div className={`relative h-[155px] ${isPic ? "bg-gradient-to-br from-[#0a5b54] to-[#0b4944]" : "bg-gradient-to-br from-sky-300 to-blue-500"} overflow-hidden`}>
        <div className="absolute inset-0 flex items-end justify-center pb-3">
          <img
            src={ruangan.path_foto || gedung_utama}
            alt={name}
            onError={(e) => {
              e.currentTarget.onerror = null;
              e.currentTarget.src = gedung_utama;
            }}
            className="absolute inset-0 w-full h-full object-cover"
          />
        </div>
        <div className={`absolute bottom-2 left-1/2 -translate-x-1/2 ${s.bg} text-white text-[9px] font-bold px-2.5 py-0.5 rounded-full whitespace-nowrap`}>
          {s.text}
        </div>
      </div>

      <div className={`${isPic ? "bg-[#0b4944]" : "bg-gradient-to-b from-[#1B4F4A] to-[#126A64]"} p-3 flex-1 flex flex-col gap-2`}>
        <h3 className="text-white font-bold text-[12px] leading-tight line-clamp-2">{name}</h3>

        <div className="flex flex-col gap-1">
        <div className={`flex items-center gap-1 ${isPic ? "text-[#e8fff9]" : "text-[#E0F2F1]"} text-[10px]`}>
            <Icon icon="mdi:office-building" width={11} />
            <span className="truncate">{gedung}</span>
          </div>
          <div className={`flex items-center gap-1 ${isPic ? "text-[#e8fff9]" : "text-[#E0F2F1]"} text-[10px]`}>
            <Icon icon="mdi:stairs" width={11} />
            <span>{lantai}</span>
          </div>
        </div>

        <div className="flex gap-1.5 mt-1">
          <button
            onClick={() => onDetail(ruangan)}
            className={`flex items-center gap-1 border ${isPic ? "border-[#e8fff9] text-[#e8fff9] hover:bg-[#1b4f4a]" : "border-white/40 text-white hover:bbg-[#20A99A]/30"} text-[10px] px-2.5 py-1 rounded-full transition`}
          >
            <Icon icon="mdi:information-outline" width={11} />
            Detail
          </button>

          {canApply ? (
            <button
              onClick={() => onAjukan(ruangan)}
              className={`flex items-center gap-1 border ${isPic ? "border-[#e8fff9] text-[#e8fff9] hover:bg-[#1b4f4a]" : "border-white/40 text-white hover:bbg-[#20A99A]/30"} text-[10px] px-2.5 py-1 rounded-full transition`}>
              <Icon icon="mdi:plus" width={11} />
              Ajukan
            </button>
          ) : (
            <button disabled className={`flex items-center gap-1 border ${isPic ? "border-[#e8fff9]/30 text-[#e8fff9]/30" : "border-white/20 text-white/40"} text-[10px] px-2.5 py-1 rounded-full cursor-not-allowed`}>
              <Icon icon="mdi:cancel" width={11} />
              {status === "MAINTENANCE" ? "Maintenance" : "Tidak Tersedia"}
            </button>
          )}
        </div>
      </div>
    </div>
  );
};

const PeminjamanRuangan = () => {
  const { currentUser } = useStateContext();
  const isPic = ["pic", "lecturer"].includes(currentUser?.role?.toLowerCase());
  const [search, setSearch] = useState("");
  const [currentPage, setCurrentPage] = useState(1);
  const [selectedRoom, setSelectedRoom] = useState(null);
  const [showModalPengajuan, setShowModalPengajuan] = useState(false);
  const [selectedPengajuanRoom, setSelectedPengajuanRoom] = useState(null);
  const [filterGedung, setFilterGedung] = useState(null);
  const [filterLantai, setFilterLantai] = useState(null);
  const [filterKapasitas, setFilterKapasitas] = useState(null);
  const [ruanganData, setRuanganData] = useState([]);
  const [gedungList, setGedungList] = useState([]);
  const [lantaiPerGedung, setLantaiPerGedung] = useState({});
  const [loading, setLoading] = useState(true);
  const [fetchError, setFetchError] = useState(false);
  const [fetchAttempt, setFetchAttempt] = useState(0);

  useEffect(() => {
    let active = true;

    axiosClient.get('/get-ruangan')
      .then(({ data }) => {
        if (!Array.isArray(data.data)) {
          throw new Error("Respons daftar ruangan tidak valid.");
        }

        const mapped = data.data.map((r) => ({
          id         : r.id,
          id_ruangan : r.id_ruangan ?? r.id,
          kode       : r.kode_ruangan,
          name       : r.name_ruangan,
          gedung     : r.name_gedung,
          lantai     : `Lantai ${r.nomor_lantai ?? "-"}`,
          kapasitas  : r.kapasitas,
          fasilitas  : Array.isArray(r.fasilitas) ? r.fasilitas : (r.fasilitas ? r.fasilitas.split(', ') : []),
          deskripsi  : r.deskripsi_ruangan,
          status     : ({
            tersedia: "TERSEDIA",
            maintenance: "MAINTENANCE",
            tidak_tersedia: "TIDAK TERSEDIA",
          }[r.status_ruangan] ?? String(r.status_ruangan ?? "").toUpperCase().replace("_", " ")),
          path_foto  : r.path_foto,
          name_pic   : r.id_number_pic,
        }));

        const gedungSet = [...new Set(mapped.map((r) => r.gedung))];

        const lantaiMap = {};
        gedungSet.forEach((gedung) => {
          lantaiMap[gedung] = [
            ...new Set(
              mapped
                .filter((r) => r.gedung === gedung)
                .map((r) => r.lantai)
            ),
          ].sort((a, b) => parseInt(a.replace('Lantai ', '')) - parseInt(b.replace('Lantai ', '')));
        });

        if (!active) return;
        setRuanganData(mapped);
        setGedungList(gedungSet);
        setLantaiPerGedung(lantaiMap);
      })
      .catch((error) => {
        console.error("Gagal memuat data ruangan:", error);
        if (active) setFetchError(true);
      })
      .finally(() => {
        if (active) setLoading(false);
      });

    return () => {
      active = false;
    };
  }, [fetchAttempt]);

  const retryFetchRuangan = () => {
    setLoading(true);
    setFetchError(false);
    setFetchAttempt((attempt) => attempt + 1);
  };

  const handleFilterGedung = (val) => {
    setFilterGedung(val);
    setFilterLantai(null);
    setCurrentPage(1);
  };

  const handleFilterLantai = (val) => {
    setFilterLantai(val);
    setCurrentPage(1);
  };

  const handleFilterKapasitas = (val) => {
    setFilterKapasitas(val);
    setCurrentPage(1);
  };

  const handleSearch = (val) => {
    setSearch(val);
    setCurrentPage(1);
  };

  const filtered = useMemo(() => {
    return ruanganData.filter((r) => {
      const matchSearch    = r.name.toLowerCase().includes(search.toLowerCase());
      const matchGedung    = !filterGedung || r.gedung === filterGedung;
      const matchLantai    = !filterLantai || r.lantai === filterLantai;
      const matchKapasitas = filterKapasitas === null || filterKapasitas === undefined || r.kapasitas >= filterKapasitas;
      return matchSearch && matchGedung && matchLantai && matchKapasitas;
    });
  }, [ruanganData, search, filterGedung, filterLantai, filterKapasitas]);

  const totalPages = Math.max(1, Math.ceil(filtered.length / ITEMS_PER_PAGE));
  const paginated  = filtered.slice((currentPage - 1) * ITEMS_PER_PAGE, currentPage * ITEMS_PER_PAGE);
  const lantaiOptions = filterGedung ? lantaiPerGedung[filterGedung] ?? [] : [];

  const pageRange = useMemo(() => {
    const delta = 2;
    const range = [];
    for (let i = Math.max(1, currentPage - delta); i <= Math.min(totalPages, currentPage + delta); i++) {
      range.push(i);
    }
    return range;
  }, [currentPage, totalPages]);

  return (
    <div
      data-pic-theme={isPic ? "true" : undefined}
      className={`min-h-screen ${isPic ? "bg-[#FBF7EE]" : "bg-[#FBF7EE]"}`}
    >
      <Sidebar />

      {selectedRoom && (
        <ModalDetail
          ruangan={selectedRoom}
          onClose={() => setSelectedRoom(null)}
          isPic={isPic}
          onAjukan={(room) => {
            setSelectedRoom(null);
            setSelectedPengajuanRoom(room);
            setShowModalPengajuan(true);
          }}
        />
      )}

      {showModalPengajuan && (
        <ModalPengajuan
          ruangan={selectedPengajuanRoom}
          onClose={() => setShowModalPengajuan(false)}
        />
      )}

      <div className="lg:ml-[300px] flex-1 lg:p-10 p-4 overflow-y-auto">
        <div className="mb-8">
          <h1 className={`${isPic ? "text-[#064b45]" : "text-[#1B4F4A]"} text-[32px] lg:mt-2 mt-12 font-extrabold`}>Daftar Ruangan</h1>
          <p className="text-gray-500 text-[14px] mt-1">
            Memilih ruangan yang tersedia berdasarkan jadwal dan kapasitas
          </p>
        </div>

        <div className={`backdrop-blur-md border rounded-3xl p-6 shadow-lg ${isPic ? "bg-white border-[#c9e2da]" : "bg-white/70 border-white/40"}`}>

          <div className="flex items-center mb-5">
            <div className={`flex-1 flex items-center bg-white rounded-full px-4 py-2 shadow-inner border ${isPic ? "border-[#c9e2da]" : "border-[#E6E0D4]"}`}>
              <input
                type="text"
                placeholder="Telusuri name ruangan..."
                value={search}
                onChange={(e) => handleSearch(e.target.value)}
                className="flex-1 outline-none text-[14px] text-gray-600 bg-transparent"
              />
              {search && (
                <button onClick={() => handleSearch("")} className="text-gray-300 hover:text-gray-500 mr-1">
                  <Icon icon="mdi:close" width={16} />
                </button>
              )}
              <button className={`bg-gradient-to-r ${isPic ? "from-[#126A64] to-[#20a99a]" : "from-[#126A64] to-[#20A99A]"} text-white rounded-full w-9 h-9 flex items-center justify-center hover:scale-105 transition flex-shrink-0`}>
                <Icon icon="mdi:magnify" />
              </button>
            </div>
          </div>

          <div className="flex gap-2 mb-5 flex-wrap items-center">
            <Dropdown
              label="Gedung"
              icon="mdi:office-building"
              options={gedungList}
              value={filterGedung}
              onChange={handleFilterGedung}
              isPic={isPic}
            />
            <Dropdown
              label="Lantai"
              icon="mdi:stairs"
              options={lantaiOptions}
              value={filterLantai}
              onChange={handleFilterLantai}
              disabled={!filterGedung}
              isPic={isPic}
            />
            <FilterKapasitas value={filterKapasitas} onChange={handleFilterKapasitas} isPic={isPic} />

            <span className="ml-auto text-[12px] text-gray-400">
              {filtered.length} ruangan ditemukan
            </span>
          </div>

          {/* Loading State */}
          {loading ? (
            <div className="flex flex-col items-center justify-center py-16 text-gray-400">
              <Icon icon="mdi:loading" width={48} className="mb-3 opacity-50 animate-spin" />
              <p className="text-[14px] font-semibold">Memuat data ruangan...</p>
            </div>
          ) : fetchError ? (
            <div className="flex flex-col items-center justify-center py-16 text-red-500">
              <Icon icon="mdi:alert-circle-outline" width={40} className="mb-3" />
              <p className="text-[14px] font-semibold">Gagal memuat data ruangan</p>
              <button onClick={retryFetchRuangan} className="mt-2 text-[12px] underline">
                Coba lagi
              </button>
            </div>
          ) : paginated.length > 0 ? (
            <div className="grid lg:grid-cols-4 md:grid-cols-2 grid-cols-1 gap-4 mb-6">
              {paginated.map((r, i) => (
                <GedungCard
                  key={i}
                  ruangan={r}
                  isPic={isPic}
                  onDetail={setSelectedRoom}
                  onAjukan={(room) => {
                    setSelectedPengajuanRoom(room);
                    setShowModalPengajuan(true);
                  }}
                />
              ))}
            </div>
          ) : (
            <div className="flex flex-col items-center justify-center py-16 text-gray-400">
              <Icon icon="mdi:magnify-close" width={48} className="mb-3 opacity-30" />
              <p className="text-[14px] font-semibold">Tidak ada ruangan yang cocok</p>
              <p className="text-[12px] mt-1">Coba ubah kata kunci atau filter</p>
            </div>
          )}

          {totalPages > 1 && (
            <div className="flex items-center justify-center gap-2 flex-wrap">
              <button
                onClick={() => setCurrentPage(1)}
                disabled={currentPage === 1}
                className={`w-9 h-9 rounded-full ${isPic ? "bg-[#126A64]" : "bg-[#126A64]"} text-white flex items-center justify-center hover:scale-105 transition disabled:opacity-40`}
              >
                <Icon icon="mdi:chevron-double-left" />
              </button>
              <button
                onClick={() => setCurrentPage((p) => Math.max(1, p - 1))}
                disabled={currentPage === 1}
                className={`w-9 h-9 rounded-full ${isPic ? "bg-[#126A64]" : "bg-[#126A64]"} text-white flex items-center justify-center hover:scale-105 transition disabled:opacity-40`}
              >
                <Icon icon="mdi:chevron-left" />
              </button>

              {pageRange[0] > 1 && <span className={`${isPic ? "text-[#126A64]" : "text-[#126A64]"} font-semibold`}>...</span>}

              {pageRange.map((p) => (
                <button
                  key={p}
                  onClick={() => setCurrentPage(p)}
                  className={`w-9 h-9 rounded-full text-[13px] font-semibold transition ${
                    currentPage === p
                      ? `${isPic ? "bg-[#126A64]" : "bg-[#126A64]"} text-white shadow-md`
                      : `${isPic ? "text-[#126A64] hover:bg-[#e8f5f1]" : "text-[#126A64] hover:bg-[#E6E0D4]"}`
                  }`}
                >
                  {p}
                </button>
              ))}

              {pageRange[pageRange.length - 1] < totalPages && <span className={`${isPic ? "text-[#126A64]" : "text-[#126A64]"} font-semibold`}>...</span>}

              <button
                onClick={() => setCurrentPage((p) => Math.min(totalPages, p + 1))}
                disabled={currentPage === totalPages}
                className={`w-9 h-9 rounded-full ${isPic ? "bg-[#126A64]" : "bg-[#126A64]"} text-white flex items-center justify-center hover:scale-105 transition disabled:opacity-40`}
              >
                <Icon icon="mdi:chevron-right" />
              </button>
              <button
                onClick={() => setCurrentPage(totalPages)}
                disabled={currentPage === totalPages}
                className={`w-9 h-9 rounded-full ${isPic ? "bg-[#126A64]" : "bg-[#126A64]"} text-white flex items-center justify-center hover:scale-105 transition disabled:opacity-40`}
              >
                <Icon icon="mdi:chevron-double-right" />
              </button>

              <span className={`${isPic ? "text-[#064b45]" : "text-[#3D0C1F]"} text-[13px] font-semibold ml-2`}>Go To</span>
              <input
                type="number"
                min={1}
                max={totalPages}
                className={`w-16 rounded-full ${isPic ? "bg-[#126A64]" : "bg-[#3D0C1F]"} text-white text-center text-[13px] px-2 py-1 outline-none shadow-inner`}
                onKeyDown={(e) => {
                  if (e.key === "Enter") {
                    const val = parseInt(e.target.value, 10);
                    if (val >= 1 && val <= totalPages) setCurrentPage(val);
                  }
                }}
              />
              <span className={`${isPic ? "text-[#064b45]" : "text-[#3D0C1F]"} text-[13px] font-semibold`}>Page</span>
            </div>
          )}
        </div>
      </div>
    </div>
  );
};

export default PeminjamanRuangan;