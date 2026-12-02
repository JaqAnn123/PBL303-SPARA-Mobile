import React, { useState, useEffect, useCallback, useMemo } from 'react';
import axiosClient from '../axios';
import {
    ResponsiveContainer,
    PieChart, Pie, Cell,
    BarChart, Bar, XAxis, YAxis, CartesianGrid, Tooltip, Legend,
} from 'recharts';

const STATUS_CONFIG = {
    approved:  { label: 'Disetujui',  bg: 'bg-emerald-100', text: 'text-emerald-800' },
    pending:   { label: 'Menunggu',   bg: 'bg-amber-100',   text: 'text-amber-800'   },
    rejected:  { label: 'Ditolak',    bg: 'bg-red-100',     text: 'text-red-800'     },
    cancelled: { label: 'Dibatalkan', bg: 'bg-gray-100',    text: 'text-gray-600'    },
};

const STATUS_COLORS = {
    approved:  '#10b981',
    pending:   '#f59e0b',
    rejected:  '#ef4444',
    cancelled: '#9ca3af',
};

// Fallback for any status value not covered above, so the UI never crashes
// even if the backend introduces a new status later.
const FALLBACK_STATUS = { label: 'Tidak diketahui', bg: 'bg-gray-100', text: 'text-gray-600' };
const FALLBACK_COLOR = '#9ca3af';

const getStatusConfig = (statusKey) =>
    STATUS_CONFIG[statusKey] ?? { ...FALLBACK_STATUS, label: statusKey ?? FALLBACK_STATUS.label };

const getStatusColor = (statusKey) => STATUS_COLORS[statusKey] ?? FALLBACK_COLOR;

const fmtDate = (iso) =>
    new Date(iso).toLocaleDateString('id-ID', { day: 'numeric', month: 'short', year: 'numeric' });

const fmtTime = (t) => (t ? t.slice(0, 5) : '-');

const toDateString = (date) => {
    const year = date.getFullYear();
    const month = String(date.getMonth() + 1).padStart(2, '0');
    const day = String(date.getDate()).padStart(2, '0');
    return `${year}-${month}-${day}`;
};

const normalizeHeadLoan = (loan) => ({
    ...loan,
    loan_id: loan.loan_id,
    peminjam: loan.name_peminjam ? { name: loan.name_peminjam } : null,
    alat: loan.equipment_name ? {
        equipment_name: loan.equipment_name,
        equipment_code: loan.equipment_code,
    } : null,
    ruangan: loan.room_name ? {
        room_name: loan.room_name,
        room_code: loan.room_code,
    } : null,
});

export default function DashboardAdmin({ isHead = false }) {
    const [filter, setFilter]         = useState('seminggu');
    const [tanggal, setTanggal]       = useState('');
    const [status, setStatus]         = useState('');
    const [data, setData]             = useState([]);
    const [meta, setMeta]             = useState(null);
    const [pagination, setPagination] = useState(null);
    const [summary, setSummary]       = useState(null);
    const [page, setPage]             = useState(1);
    const [loading, setLoading]       = useState(false);
    const [error, setError]           = useState(null);

    const fetchData = useCallback(() => {
        setLoading(true);
        setError(null);

        const anchorDate = tanggal ? new Date(`${tanggal}T00:00:00`) : new Date();
        let payload = {};

        if (isHead) {
            if (filter === 'seminggu') {
                const start = new Date(anchorDate);
                const weekday = start.getDay() || 7;
                start.setDate(start.getDate() - weekday + 1);
                const end = new Date(start);
                end.setDate(start.getDate() + 6);
                payload = {
                    tanggal_mulai: toDateString(start),
                    tanggal_selesai: toDateString(end),
                };
            } else if (filter === 'sebulan') {
                payload = {
                    bulan: anchorDate.getMonth() + 1,
                    tahun: anchorDate.getFullYear(),
                };
            } else if (tanggal) {
                payload.tanggal = tanggal;
            }

            if (status) payload.status = status;

            axiosClient.get('/kepala/monitoring-peminjaman', { params: payload })
                .then((res) => {
                    if (!Array.isArray(res.data?.data)) {
                        throw new Error('Respons monitoring ketua tidak valid.');
                    }
                    setData(res.data.data.map(normalizeHeadLoan));
                    setMeta(null);
                    setPagination(null);
                    setSummary(null);
                })
                .catch((err) => {
                    console.error('Gagal mengambil data dashboard ketua:', err);
                    setError(err.response?.data?.message ?? 'Gagal memuat data.');
                })
                .finally(() => setLoading(false));
            return;
        }

        if (filter === 'seminggu' || filter === 'sebulan') {
            payload.filter = filter;
            if (tanggal) payload.tanggal = tanggal;
        } else if (filter === 'custom' && tanggal) {
            payload.tanggal = tanggal;
        }

        if (status) payload.status = status;
        payload.page = page;

        axiosClient.post('/peminjaman-rekapitulasi', payload)
            .then((res) => {
                const rows = res.data?.data?.data;
                if (!Array.isArray(rows) || !res.data?.data?.current_page || !res.data?.summary) {
                    throw new Error('Respons rekapitulasi tidak valid.');
                }
                setData(rows);
                setMeta(res.data.meta);
                setPagination(res.data.data);
                setSummary(res.data.summary);
            })
            .catch((err) => {
                console.error('Gagal mengambil data peminjaman:', err);
                setError(err.response?.data?.message ?? 'Gagal memuat data.');
            })
            .finally(() => {
                setLoading(false);
            });
    }, [filter, tanggal, status, page, isHead]);

    useEffect(() => { fetchData(); }, [fetchData]);

    // Tally counts dynamically per status found in the data, so any status
    // value (including ones not in STATUS_CONFIG) is still counted correctly.
    const counts = useMemo(() => {
        const base = {
            total:    summary?.total ?? pagination?.total ?? data.length,
            approved: 0,
            pending:  0,
            rejected: 0,
            cancelled: 0,
        };

        if (summary?.by_status) {
            Object.entries(summary.by_status).forEach(([key, count]) => {
                base[key] = Number(count);
            });
        } else {
            data.forEach((x) => {
                const key = x.approval_status;
                base[key] = (base[key] ?? 0) + 1;
            });
        }

        return base;
    }, [data, pagination, summary]);

    const statusChartData = useMemo(() => {
        // Union of known statuses + any unexpected ones present in the data,
        // so the pie chart reflects reality even with unrecognized statuses.
        const knownKeys = Object.keys(STATUS_CONFIG);
        const dataKeys = Object.keys(counts).filter((k) => k !== 'total');
        const allKeys = Array.from(new Set([...knownKeys, ...dataKeys]));

        return allKeys
            .map((key) => ({
                key,
                name: getStatusConfig(key).label,
                value: counts[key] ?? 0,
            }))
            .filter((item) => item.value > 0);
    }, [counts]);

    const summaryByDate = summary?.by_date;

    const dailyChartData = useMemo(() => {
        const grouped = {};

        const chartRows = summaryByDate ?? data.map((loan) => ({
            activity_date: loan.activity_date,
            approval_status: loan.approval_status,
            total: 1,
        }));

        chartRows.forEach((row) => {
            const tgl = row.activity_date?.slice(0, 10);
            if (!tgl) return;
            if (!grouped[tgl]) grouped[tgl] = { tanggal: tgl };
            const key = row.approval_status;
            grouped[tgl][key] = (grouped[tgl][key] ?? 0) + Number(row.total);
        });

        return Object.values(grouped)
            .sort((a, b) => a.tanggal.localeCompare(b.tanggal))
            .map((item) => ({ ...item, label: fmtDate(item.tanggal) }));
    }, [data, summaryByDate]);

    return (
        <>
            {/* ── Header ─────────────────────────────────────────── */}
            <div className="mb-6">
                <h1 className="text-[#1B4F4A] text-[26px] lg:text-[32px] font-extrabold leading-tight">
                    Dashboard
                </h1>
                <p className="text-sm text-gray-500 mt-1">
                    Rekapitulasi data peminjaman ruangan &amp; alat
                </p>
            </div>

            {/* ── Filter bar ─────────────────────────────────────── */}
            <div className="flex flex-wrap gap-2 items-center mb-4">
                {[
                    { key: 'seminggu', label: 'Minggu ini' },
                    { key: 'sebulan',  label: 'Bulan ini'  },
                    { key: 'custom',   label: 'Custom'     },
                ].map(({ key, label }) => (
                    <button
                        key={key}
                        onClick={() => {
                            setFilter(key);
                            setPage(1);
                            if (key !== 'custom') setTanggal('');
                        }}
                        className={`px-4 py-1.5 rounded-full text-sm font-medium border transition
                            ${filter === key
                                ? 'bg-[#126A64] text-white border-[#126A64]'
                                : 'bg-white text-gray-600 border-[#DCE7E3] hover:bg-[#E8F4F1]'}`}
                    >
                        {label}
                    </button>
                ))}

                <input
                    type="date"
                    value={tanggal}
                    onChange={(e) => { setTanggal(e.target.value); setPage(1); }}
                    className="text-sm px-3 py-1.5 rounded-lg border border-[#DCE7E3] bg-white text-gray-700 focus:border-[#20A99A] focus:outline-none"
                />

                <select
                    value={status}
                    onChange={(e) => { setStatus(e.target.value); setPage(1); }}
                    className="text-sm px-3 py-1.5 rounded-lg border border-[#DCE7E3] bg-white text-gray-700 focus:border-[#20A99A] focus:outline-none"
                >
                    <option value="">Semua status</option>
                    <option value="pending">Menunggu</option>
                    <option value="approved">Disetujui</option>
                    <option value="rejected">Ditolak</option>
                    {isHead && <option value="cancelled">Dibatalkan</option>}
                </select>

                <button
                    onClick={fetchData}
                    className="px-4 py-1.5 rounded-lg bg-white border border-[#DCE7E3] text-sm text-gray-600 hover:bg-[#E8F4F1]"
                >
                    ↻ Muat ulang
                </button>
            </div>

            {/* ── Meta rentang ───────────────────────────────────── */}
            {meta && (
                <div className="text-xs text-gray-500 bg-white/70 border-l-4 border-[#20A99A] rounded px-3 py-2 mb-4">
                    {meta.filter_aktif === 'seminggu' && `Minggu: ${meta.dari} – ${meta.sampai}`}
                    {meta.filter_aktif === 'sebulan'  && `Bulan: ${meta.dari} – ${meta.sampai}`}
                    {meta.filter_aktif === 'custom'   && (meta.tanggal
                        ? `Tanggal: ${meta.tanggal}`
                        : `Range: ${meta.dari} – ${meta.sampai}`)}
                    {pagination && ` · ${pagination.total} data ditemukan`}
                </div>
            )}

            {/* ── Stat cards ─────────────────────────────────────── */}
            <div className="grid grid-cols-2 md:grid-cols-5 gap-3 mb-5">
                {[
                    { key: 'total',     label: 'Total',      color: 'text-[#1B4F4A]'   },
                    { key: 'approved',  label: 'Disetujui',  color: 'text-emerald-700' },
                    { key: 'pending',   label: 'Menunggu',   color: 'text-amber-700'   },
                    { key: 'rejected',  label: 'Ditolak',    color: 'text-red-700'     },
                    { key: 'cancelled', label: 'Dibatalkan', color: 'text-gray-500'    },
                ].map(({ key, label, color }) => (
                    <div key={key} className="bg-white/80 border border-[#E1EAE6] rounded-xl p-4 shadow-sm">
                        <p className="text-xs text-gray-500 mb-1">{label}</p>
                        <p className={`text-2xl font-semibold ${color}`}>{counts[key] ?? 0}</p>
                    </div>
                ))}
            </div>

            {/* ── Grafik ─────────────────────────────────────────── */}
            {!loading && !error && data.length > 0 && (
                <div className="grid grid-cols-1 lg:grid-cols-5 gap-3 mb-5">
                    <div className="lg:col-span-2 bg-white/80 border border-[#E1EAE6] rounded-xl p-4 shadow-sm">
                        <p className="text-sm font-medium text-gray-700 mb-2">Distribusi Status</p>
                        <ResponsiveContainer width="100%" height={220}>
                            <PieChart>
                                <Pie
                                    data={statusChartData}
                                    dataKey="value"
                                    nameKey="name"
                                    innerRadius={50}
                                    outerRadius={80}
                                    paddingAngle={3}
                                >
                                    {statusChartData.map((entry) => (
                                        <Cell key={entry.key} fill={getStatusColor(entry.key)} />
                                    ))}
                                </Pie>
                                <Tooltip />
                                <Legend verticalAlign="bottom" height={28} />
                            </PieChart>
                        </ResponsiveContainer>
                    </div>

                    <div className="lg:col-span-3 bg-white/80 border border-[#E1EAE6] rounded-xl p-4 shadow-sm">
                        <p className="text-sm font-medium text-gray-700 mb-2">Peminjaman per Tanggal</p>
                        <ResponsiveContainer width="100%" height={220}>
                            <BarChart data={dailyChartData}>
                                <CartesianGrid strokeDasharray="3 3" vertical={false} />
                                <XAxis dataKey="label" tick={{ fontSize: 11 }} />
                                <YAxis allowDecimals={false} tick={{ fontSize: 11 }} />
                                <Tooltip />
                                <Legend verticalAlign="bottom" height={28} />
                                <Bar dataKey="approved"  stackId="a" name="Disetujui"  fill={STATUS_COLORS.approved} />
                                <Bar dataKey="pending"   stackId="a" name="Menunggu"   fill={STATUS_COLORS.pending} />
                                <Bar dataKey="rejected"  stackId="a" name="Ditolak"    fill={STATUS_COLORS.rejected} />
                                <Bar dataKey="cancelled" stackId="a" name="Dibatalkan" fill={STATUS_COLORS.cancelled} radius={[4, 4, 0, 0]} />
                            </BarChart>
                        </ResponsiveContainer>
                    </div>
                </div>
            )}

            {/* ── States ─────────────────────────────────────────── */}
            {loading && (
                <div className="text-center py-12 text-gray-400 text-sm">Memuat data...</div>
            )}

            {error && !loading && (
                <div className="bg-red-50 text-red-700 text-sm rounded-xl px-4 py-3">{error}</div>
            )}

            {!loading && !error && data.length === 0 && (
                <div className="text-center py-12 text-gray-400 text-sm">
                    Tidak ada data peminjaman pada periode ini.
                </div>
            )}

            {/* ── List kartu ─────────────────────────────────────── */}
            {!loading && !error && data.length > 0 && (
                <div className="flex flex-col gap-3">
                    {data.map((p) => {
                        const st   = getStatusConfig(p.approval_status);
                        const aset = p.alat
                            ? { icon: '🖥', label: p.alat.equipment_name }
                            : p.ruangan
                            ? { icon: '🚪', label: `${p.ruangan.room_name} (${p.ruangan.room_code})` }
                            : null;

                        return (
                            <div
                                key={p.loan_id}
                                className="bg-white/85 backdrop-blur-sm rounded-xl px-4 py-3 shadow-sm border border-[#E1EAE6]"
                            >
                                <div className="flex items-start justify-between gap-3 mb-2">
                                    <div>
                                        <p className="text-sm font-medium text-gray-800">{p.activity_name}</p>
                                        <p className="text-xs text-gray-400 mt-0.5">
                                            {p.activity_type === 'academic' ? 'Akademik' : p.activity_type === 'non-academic' ? 'Non-akademik' : p.activity_type} · {p.peminjam?.name}
                                        </p>
                                    </div>
                                    <span className={`text-xs font-medium px-2.5 py-1 rounded-full shrink-0 ${st.bg} ${st.text}`}>
                                        {st.label}
                                    </span>
                                </div>

                                <div className="flex flex-wrap gap-x-4 gap-y-1 text-xs text-gray-400">
                                    <span>📅 {fmtDate(p.activity_date)}</span>
                                    <span>🕐 {fmtTime(p.start_time)} – {fmtTime(p.end_time)}</span>
                                    {aset && <span>{aset.icon} {aset.label}</span>}
                                </div>
                            </div>
                        );
                    })}
                </div>
            )}

            {/* ── Pagination info ────────────────────────────────── */}
            {pagination && pagination.last_page > 1 && (
                <div className="flex items-center justify-center gap-3 mt-4 text-xs text-gray-500">
                    <button
                        type="button"
                        onClick={() => setPage((current) => Math.max(1, current - 1))}
                        disabled={pagination.current_page <= 1 || loading}
                        className="rounded-lg border border-[#DCE7E3] bg-white px-3 py-1.5 hover:bg-[#E8F4F1] disabled:opacity-40"
                    >
                        Sebelumnya
                    </button>
                    <span>
                        Halaman {pagination.current_page} dari {pagination.last_page}
                        {' '}· {pagination.total} total
                    </span>
                    <button
                        type="button"
                        onClick={() => setPage((current) => Math.min(pagination.last_page, current + 1))}
                        disabled={pagination.current_page >= pagination.last_page || loading}
                        className="rounded-lg border border-[#DCE7E3] bg-white px-3 py-1.5 hover:bg-[#E8F4F1] disabled:opacity-40"
                    >
                        Berikutnya
                    </button>
                </div>
            )}
        </>
    );
}