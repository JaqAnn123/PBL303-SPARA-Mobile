import React, { useState, useEffect } from "react";
import Sidebar from "../Components/Sidebar";
import { Icon } from "@iconify/react";
import FilterDropdown from "../Components/FilterDropdown";
import ModalPengajuan from "../Components/ModalPengajuanPeralatan";
import axiosClient from "../axios";
import peralatanImg from "../assets/peralatan.jpg";
import { useStateContext } from "../Contexts/context.jsx";

const statusStyles = {
  tersedia: { bg: "bg-green-500", text: "TERSEDIA" },
  available: { bg: "bg-green-500", text: "TERSEDIA" },
  maintenance: { bg: "bg-yellow-500", text: "MAINTENANCE" },
};


const EquipmentCard = ({ name, deskripsi, status, path_foto, onDetail, onAjukan }) => {
  const normalizedStatus = status?.toLowerCase();
  const s = statusStyles[normalizedStatus] || { bg: "bg-gray-500", text: "STATUS TIDAK DIKETAHUI" };
  const canApply = normalizedStatus === "tersedia" || normalizedStatus === "available";

  return (
    <div className="bg-white rounded-2xl overflow-hidden border border-[#C9DED8] shadow-md hover:scale-[1.02] hover:shadow-xl transition duration-300">

      <div className="relative h-[120px] bg-[#126A64] overflow-hidden">
        <img
          src={path_foto || peralatanImg}
          alt={name || "equipment"}
          onError={(e) => {
            e.currentTarget.onerror = null;
            e.currentTarget.src = peralatanImg;
          }}
          className="w-full h-full object-cover"
        />

        <div className={`absolute bottom-2 left-1/2 -translate-x-1/2 ${s.bg} text-white text-[9px] font-bold px-3 py-1 rounded-full`}>
          {s.text}
        </div>
      </div>

      {/* CONTENT */}
      <div className="bg-[#1B4F4A] p-3 flex flex-col gap-2">

        <h3 className="text-white font-bold text-[12px] leading-tight line-clamp-2">
          {name}
        </h3>

        <div className="flex items-center gap-1 text-[#D8EEE8] text-[10px]">
          <Icon icon="mdi:text" width={11} />
          <span className="line-clamp-2">
            {deskripsi || "Tidak ada deskripsi"}
          </span>
        </div>

        {/* ACTION */}
        <div className="flex gap-1.5 mt-1">

          <button
            onClick={onDetail}
            className="flex-1 flex items-center justify-center gap-1 border border-[#C9DED8] text-[#E8FFF9] hover:bg-[#126A64] text-[10px] px-2 py-1 rounded-full transition"
          >
            <Icon icon="mdi:information-outline" width={11} />
            Detail
          </button>

          {canApply ? (
            <button
              onClick={onAjukan}
              className="flex-1 flex items-center justify-center gap-1 border border-[#C9DED8] text-[#E8FFF9] hover:bg-[#126A64] text-[10px] px-2 py-1 rounded-full transition">
              <Icon icon="mdi:plus" width={11} />
              Ajukan
            </button>
          ) : (
            <button
              disabled
              className="flex-1 flex items-center justify-center gap-1 border border-[#C9DED8]/30 text-[#D8EEE8]/40 text-[10px] px-2 py-1 rounded-full cursor-not-allowed"
            >
              <Icon icon="mdi:cancel" width={11} />
              {s.text}
            </button>
          )}

        </div>
      </div>
    </div>
  );
};

/* MAIN PAGE */
const PeminjamanPeralatan = () => {
  const { currentUser } = useStateContext();
  const isPic = ["pic", "lecturer"].includes(currentUser?.role?.toLowerCase());
  const [search, setSearch] = useState("");
  const [currentPage, setCurrentPage] = useState(1);
  const [selectedEquipment, setSelectedEquipment] = useState(null);

  const [showModal, setShowModal] = useState(false);
  const [selectedItem, setSelectedItem] = useState(null);

  const [equipments, setEquipments] = useState([]);
  const [loading, setLoading] = useState(true);
  const [loadError, setLoadError] = useState("");
  const [filterStatus, setFilterStatus] = useState(null);

  const ITEMS_PER_PAGE = 6;

  /* FILTER */
  const filtered = equipments.filter((item) => {
    const matchSearch = (item.name ?? "").toLowerCase().includes(search.toLowerCase());
    const matchStatus =
      !filterStatus || (item.status ?? "").toLowerCase() === filterStatus;

    return matchSearch && matchStatus;
  });

  const totalPages = Math.max(1, Math.ceil(filtered.length / ITEMS_PER_PAGE));

  const paginated = filtered.slice(
    (currentPage - 1) * ITEMS_PER_PAGE,
    currentPage * ITEMS_PER_PAGE
  );

  useEffect(() => {
    axiosClient
      .get("/get-alat")
      .then(({ data }) => {
        if (!Array.isArray(data.data)) {
          throw new Error("Format data peralatan dari server tidak valid.");
        }
        const mapped = data.data.map((item) => {
          const status = (item?.equipment_status ?? item?.status_alat ?? "").toLowerCase();
          return {
            id: item?.equipment_id ?? item?.id,
            name: item?.equipment_name ?? item?.name_alat ?? "",
            kode: item?.equipment_code ?? item?.kode_alat ?? "",
            deskripsi: item?.equipment_description ?? item?.deskripsi_alat ?? "",
            status: status === "available" ? "tersedia" : status,
            path_foto: item?.photo_path ?? item?.path_foto ?? null,
          };
        });
        setEquipments(mapped);
      })
      .catch((err) => {
        console.error("Gagal memuat peralatan:", err);
        setLoadError("Gagal memuat data peralatan. Silakan coba lagi.");
      })
      .finally(() => setLoading(false));
  }, []);

  const statusOptions = [
    ...new Set(equipments.map((item) => item.status).filter(Boolean)),
  ].map((status) => ({
    value: status.toLowerCase(),
    label: status.charAt(0).toUpperCase() + status.slice(1),
  }));

  return (
    <div data-pic-theme={isPic ? "true" : undefined} className="bg-[#FBF7EE] min-h-screen">
      <Sidebar />

      {/* ================= MODAL ================= */}
      {selectedEquipment && (
        <div
          className="fixed inset-0 z-50 flex items-center justify-center bg-black/50"
          onClick={() => setSelectedEquipment(null)}
        >
          <div
            className="bg-white rounded-2xl overflow-hidden w-[380px] max-w-[90vw] shadow-2xl"
            onClick={(e) => e.stopPropagation()}
          >
            {/* HEADER */}
            <div className="bg-[#1B4F4A] p-4 flex justify-between">
              <div>
                <h2 className="text-white font-bold text-[15px]">
                  {selectedEquipment.name}
                </h2>
                <p className="text-[11px] text-[#D8EEE8]">
                  Kode: {selectedEquipment.kode}
                </p>
              </div>

              <button
                onClick={() => setSelectedEquipment(null)}
                className="text-white bg-white/20 rounded-full w-7 h-7 flex items-center justify-center"
              >
                ×
              </button>
            </div>

            {/* BODY */}
            <div className="relative h-[120px] bg-[#126A64] overflow-hidden">
              <img
                src={selectedEquipment.path_foto || peralatanImg}
                alt={selectedEquipment.name || "equipment"}
                onError={(e) => {
                  e.currentTarget.onerror = null;
                  e.currentTarget.src = peralatanImg;
                }}
                className="w-full h-full object-cover"
              />
            </div>

            <div className="p-4 flex flex-col gap-2.5">

              <span className={`text-[10px] px-2 py-1 rounded-full w-fit ${statusStyles[selectedEquipment.status]?.bg || "bg-gray-400"} text-white`}>
                {selectedEquipment.status}
              </span>

              <p className="text-[11px] text-gray-600 bg-[#E8F4F1] p-2.5 rounded-lg">
                {selectedEquipment.deskripsi}
              </p>
            </div>

            {/* FOOTER */}
            <div className="px-4 pb-4 flex gap-2">
              <button
                onClick={() => setSelectedEquipment(null)}
                className="flex-1 border border-[#C9DED8] text-[#126A64] rounded-full py-2 text-[12px]"
              >
                Tutup
              </button>

              <button
                onClick={() => {
                  setSelectedItem(selectedEquipment);
                  setSelectedEquipment(null);
                  setShowModal(true);
                }}
                className="flex-1 flex items-center justify-center gap-1 border border-[#C9DED8] text-[#126A64] text-[10px] px-2 py-1 rounded-full hover:bg-[#E8F4F1] transition"
              >
                <Icon icon="mdi:plus" width={11} />
                Ajukan Peminjaman
              </button>
            </div>
          </div>
        </div>
      )}

      {/* ================= CONTENT ================= */}
      <div className="lg:ml-[300px] flex-1 lg:p-10 p-4">

        <h1 className="text-[32px] font-extrabold lg:mt-2 mt-12 text-[#064B45]">
          Daftar Peralatan
        </h1>

        <p className="text-gray-500 text-[14px] mb-6">
          Memilih Peralatan yang tersedia berdasarkan kebutuhan
        </p>

        {/* SEARCH */}
        <div className="bg-white/70 backdrop-blur-md rounded-3xl p-6 shadow-lg">

          <div className="flex items-center mb-5">
            <div className="flex-1 flex items-center bg-white rounded-full px-4 py-2 border border-[#C9DED8]">
              <input
                value={search}
                onChange={(e) => setSearch(e.target.value)}
                placeholder="telusuri peralatan..."
                className="flex-1 outline-none text-sm"
              />
              <button className="bg-gradient-to-r from-[#126A64] to-[#064B45] text-white rounded-full w-9 h-9 flex items-center justify-center">
                <Icon icon="mdi:magnify" />
              </button>
            </div>
          </div>

          <div className="flex gap-3 mb-6">
            <FilterDropdown
              label="Status"
              icon="mdi:filter-variant"
              options={statusOptions}
              value={filterStatus}
              onChange={(value) => {
                setFilterStatus(value);
                setCurrentPage(1);
              }}
              isPic={isPic}
            />
          </div>

          {/* GRID */}
          <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-5 mb-6">
            {loading ? (
              <p className="col-span-full py-8 text-center text-gray-500">Memuat data peralatan...</p>
            ) : loadError ? (
              <p className="col-span-full py-8 text-center text-red-600">{loadError}</p>
            ) : paginated.length === 0 ? (
              <p className="col-span-full py-8 text-center text-gray-500">Tidak ada peralatan yang sesuai.</p>
            ) : (
              paginated.map((item) => (
                <EquipmentCard
                  key={item.id ?? item.kode}
                  {...item}
                  onDetail={() => setSelectedEquipment(item)}
                  onAjukan={() => {
                    setSelectedItem(item);
                    setShowModal(true);
                  }}
                />
              ))
            )}
          </div>

          {/* PAGINATION */}
          {totalPages > 1 && (
            <div className="flex items-center justify-center gap-2 flex-wrap">

              {/* FIRST PAGE */}
              <button
                onClick={() => setCurrentPage(1)}
                disabled={currentPage === 1}
                className="w-9 h-9 rounded-full bg-[#126A64] text-white flex items-center justify-center disabled:opacity-40 hover:scale-105 transition"
              >
                <Icon icon="mdi:chevron-double-left" />
              </button>

              {/* PREV */}
              <button
                onClick={() => setCurrentPage((p) => Math.max(1, p - 1))}
                disabled={currentPage === 1}
                className="w-9 h-9 rounded-full bg-[#126A64] text-white flex items-center justify-center disabled:opacity-40 hover:scale-105 transition"
              >
                <Icon icon="mdi:chevron-left" />
              </button>

              {/* LEFT ELLIPSIS */}
              {currentPage > 3 && (
                <span className="text-[#126A64] font-semibold">...</span>
              )}

              {/* PAGE NUMBERS (dynamic like teman kamu) */}
              {Array.from({ length: totalPages }, (_, i) => i + 1)
                .filter((p) => {
                  return (
                    p === currentPage ||
                    p === currentPage - 1 ||
                    p === currentPage + 1
                  );
                })
                .map((p) => (
                  <button
                    key={p}
                    onClick={() => setCurrentPage(p)}
                    className={`w-9 h-9 rounded-full text-[13px] font-semibold transition ${currentPage === p
                        ? "bg-[#126A64] text-white shadow-md"
                        : "text-[#126A64] hover:bg-[#E8F4F1]"
                      }`}
                  >
                    {p}
                  </button>
                ))}

              {/* RIGHT ELLIPSIS */}
              {currentPage < totalPages - 2 && (
                <span className="text-[#126A64] font-semibold">...</span>
              )}

              {/* NEXT */}
              <button
                onClick={() => setCurrentPage((p) => Math.min(totalPages, p + 1))}
                disabled={currentPage === totalPages}
                className="w-9 h-9 rounded-full bg-[#126A64] text-white flex items-center justify-center disabled:opacity-40 hover:scale-105 transition"
              >
                <Icon icon="mdi:chevron-right" />
              </button>

              {/* LAST PAGE */}
              <button
                onClick={() => setCurrentPage(totalPages)}
                disabled={currentPage === totalPages}
                className="w-9 h-9 rounded-full bg-[#126A64] text-white flex items-center justify-center disabled:opacity-40 hover:scale-105 transition"
              >
                <Icon icon="mdi:chevron-double-right" />
              </button>

              {/* GO TO */}
              <span className="text-[#064B45] text-[13px] font-semibold ml-2">
                Go To
              </span>

              <input
                type="number"
                min={1}
                max={totalPages}
                className="w-16 rounded-full bg-[#1B4F4A] text-white text-center text-[13px] px-2 py-1 outline-none shadow-inner"
                onKeyDown={(e) => {
                  if (e.key === "Enter") {
                    const val = parseInt(e.target.value, 10);
                    if (val >= 1 && val <= totalPages) {
                      setCurrentPage(val);
                    }
                  }
                }}
              />

              <span className="text-[#064B45] text-[13px] font-semibold">
                Page
              </span>
            </div>
          )}
        </div>
      </div>
      {showModal && (
        <ModalPengajuan
          peralatan={selectedItem}
          onClose={() => setShowModal(false)}
          onSuccess={() => {
            setShowModal(false);
          }}
        />
      )}

    </div>
  );
};

export default PeminjamanPeralatan;