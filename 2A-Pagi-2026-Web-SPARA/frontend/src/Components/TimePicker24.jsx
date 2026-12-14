/**
 * TimePicker24 — Material Clock Time Picker (12h AM/PM UI -> 24h HH:mm output)
 */

import { useState, useRef, useEffect, } from "react";
import { Icon } from "@iconify/react";

const pad = (n) => String(n).padStart(2, "0");
const CLOCK_HOURS = ["12", "1", "2", "3", "4", "5", "6", "7", "8", "9", "10", "11"];
const CLOCK_MINUTES = ["00", "05", "10", "15", "20", "25", "30", "35", "40", "45", "50", "55"];

function to24HourString(hour12, minute, period) {
  let h = parseInt(hour12, 10);
  if (period === "AM") {
    if (h === 12) h = 0;
  } else {
    if (h !== 12) h += 12;
  }
  return `${pad(h)}:${pad(minute)}`;
}

function from24HourString(val) {
  if (!val || !val.includes(":")) {
    return { hour12: "8", minute: "00", period: "AM" };
  }
  const [rawH, rawM] = val.split(":");
  const h24 = parseInt(rawH, 10);
  const m = pad(parseInt(rawM || "0", 10));
  const period = h24 >= 12 ? "PM" : "AM";
  let h12 = h24 % 12;
  if (h12 === 0) h12 = 12;
  return { hour12: String(h12), minute: m, period };
}

export default function TimePicker24({
  value = "",
  onChange,
  label,
  required = false,
  disabled = false,
  minTime = "",
  placeholder,
}) {
  const [open, setOpen] = useState(false);
  const [mode, setMode] = useState("hour"); // "hour" | "minute"
  const [hour12, setHour12] = useState("8");
  const [minute, setMinute] = useState("00");
  const [period, setPeriod] = useState("AM");
  const [manualMode, setManualMode] = useState(false);
  const [isDragging, setIsDragging] = useState(false);
  const [hourInput, setHourInput] = useState("8");
  const [minuteInput, setMinuteInput] = useState("00");
  const modalRef = useRef(null);
  const dialRef = useRef(null);

  // label mulai / selesai
  const isEndTime =
    Boolean(minTime) ||
    (typeof label === "string" && label.toLowerCase().includes("selesai"));
  const triggerText = value || placeholder || (isEndTime ? "Selesai" : "Mulai");

  // Tutup saat klik di luar
   useEffect(() => {
    const handleEsc = (e) => {
      if (e.key === "Escape") setOpen(false);
    };
    if (open) window.addEventListener("keydown", handleEsc);
    return () => window.removeEventListener("keydown", handleEsc);
  }, [open]);

  const syncManualFromState = (hVal, mVal) => {
    setHourInput(String(parseInt(hVal, 10)));
    setMinuteInput(pad(parseInt(mVal, 10) || 0));
  };

  const handleOpen = () => {
    if (disabled) return;
    const initial = value
      ? from24HourString(value)
      : minTime
        ? from24HourString(minTime)
        : { hour12: "8", minute: "00", period: "AM" };

    setHour12(initial.hour12);
    setMinute(initial.minute);
    setPeriod(initial.period);
    syncManualFromState(initial.hour12, initial.minute);
    setManualMode(false);
    setMode("hour");
    setOpen(true);
  };

  const isSlotAllowed = (h12Val, mVal, periodVal) => {
    if (!minTime) return true;
    const candidate = to24HourString(h12Val, mVal, periodVal);
    return candidate >= minTime;
  };

  const getPosition = (index, total, radius) => {
    const angle = (index / total) * 2 * Math.PI - Math.PI / 2;
    return {
      x: Math.cos(angle) * radius,
      y: Math.sin(angle) * radius,
    };
  };

  const getHandStyle = () => {
    if (mode === "hour") {
      const idx = CLOCK_HOURS.indexOf(hour12);
      const deg = (idx >= 0 ? idx : 0) * 30 - 90;
      return { deg, len: 88 };
    }
    const mNum = parseInt(minute, 10) || 0;
    const deg = mNum * 6 - 90;
    return { deg, len: 88 };
  };

  const { deg, len } = getHandStyle();

  const updateFromPointer = (clientX, clientY) => {
    if (!dialRef.current) return;
    const rect = dialRef.current.getBoundingClientRect();
    const cx = rect.left + rect.width / 2;
    const cy = rect.top + rect.height / 2;
    let angleDeg = (Math.atan2(clientY - cy, clientX - cx) * 180) / Math.PI + 90;
    if (angleDeg < 0) angleDeg += 360;

    if (mode === "hour") {
      const hourIndex = Math.round(angleDeg / 30) % 12;
      const nextHour = CLOCK_HOURS[hourIndex];
      if (isSlotAllowed(nextHour, minute, period)) {
        setHour12(nextHour);
        syncManualFromState(nextHour, minute);
      }
    } else {
      const nextMinute = pad(Math.round(angleDeg / 6) % 60);
      if (isSlotAllowed(hour12, nextMinute, period)) {
        setMinute(nextMinute);
        syncManualFromState(hour12, nextMinute);
      }
    }
  };

  // Scroll ke item aktif saat dropdown terbuka
  useEffect(() => {
    if (!isDragging) return;
    const onMove = (e) => {
      const pt = e.touches?.[0] || e;
      updateFromPointer(pt.clientX, pt.clientY);
    };
    const onUp = () => {
      setIsDragging(false);
      if (mode === "hour") setMode("minute");
    };
    window.addEventListener("mousemove", onMove);
    window.addEventListener("touchmove", onMove, { passive: true });
    window.addEventListener("mouseup", onUp);
    window.addEventListener("touchend", onUp);
    return () => {
      window.removeEventListener("mousemove", onMove);
      window.removeEventListener("touchmove", onMove);
      window.removeEventListener("mouseup", onUp);
      window.removeEventListener("touchend", onUp);
    };
  }, [isDragging, mode, hour12, minute, period, minTime]);

  const handleSelectHour = (h) => {
    if (!isSlotAllowed(h, minute, period)) return;
    setHour12(h);
    syncManualFromState(h, minute);
    setMode("minute");
  };

  const handleSelectMinute = (m) => {
    if (!isSlotAllowed(hour12, m, period)) return;
    setMinute(m);
    syncManualFromState(hour12, m);
  };

  const handleSelectPeriod = (nextPeriod) => {
    setPeriod(nextPeriod);
  };

  const handleHourInputChange = (e) => {
    const val = e.target.value.replace(/\D/g, "").slice(0, 2);
    setHourInput(val);
    const num = parseInt(val, 10);
    if (num >= 1 && num <= 12 && isSlotAllowed(String(num), minute, period)) {
      setHour12(String(num));
    }
  };

  const handleMinuteInputChange = (e) => {
    const val = e.target.value.replace(/\D/g, "").slice(0, 2);
    setMinuteInput(val);
    const num = parseInt(val, 10);
    if (num >= 0 && num <= 59 && isSlotAllowed(hour12, pad(num), period)) {
      setMinute(pad(num));
    }
  };

  const handleToggleManualMode = () => {
    if (!manualMode) syncManualFromState(hour12, minute);
    setManualMode((prev) => !prev);
  };

  const handleConfirm = () => {
    let finalHour = hour12;
    let finalMinute = minute;

    if (manualMode) {
      const hNum = Math.min(12, Math.max(1, parseInt(hourInput || hour12, 10) || 1));
      const mNum = Math.min(59, Math.max(0, parseInt(minuteInput || minute, 10) || 0));
      finalHour = String(hNum);
      finalMinute = pad(mNum);
    }

    const result24 = to24HourString(finalHour, finalMinute, period);
    if (minTime && result24 < minTime) return;
    onChange(result24);
    setOpen(false);
  };

  return (
    <div className="flex flex-col gap-1">
      {label && (
        <label className="text-[13px] font-medium text-[#3D0C1F]">
          {label} {required && <span className="text-red-500">*</span>}
        </label>
      )}

      {/* Tombol Input ("Mulai" / "Selesai") */}
      <button
        type="button"
        disabled={disabled}
        onClick={handleOpen}
        className={`w-full flex items-center justify-between border rounded-lg px-3 py-2 text-sm font-medium text-left transition
          ${
            disabled
              ? "bg-gray-100 border-gray-200 text-gray-400 cursor-not-allowed"
              : "bg-white border-gray-300 hover:border-[#135340]"
          }`}
      >
        <span className="flex items-center gap-2.5 min-w-0">
          <Icon
            icon="mdi:clock-time-four-outline"
            width={18}
            className={disabled ? "text-gray-400 flex-shrink-0" : "text-[#374151] flex-shrink-0"}
          />
          <span className={`truncate ${value ? "text-[#111827] font-semibold" : "text-gray-500"}`}>
            {triggerText}
          </span>
        </span>
        <Icon
          icon="mdi:chevron-down"
          width={18}
          className={disabled ? "text-gray-300 flex-shrink-0 ml-2" : "text-gray-500 flex-shrink-0 ml-2"}
        />
      </button>

      {/* Dialog Jam Bulat */}
      {open && (
        <div
          className="absolute inset-0 z-[300] flex items-center justify-center bg-black/45 p-4"
          onClick={(e) => {
            if (modalRef.current && !modalRef.current.contains(e.target)) {
              setOpen(false);
            }
          }}
        >
          <div
            ref={modalRef}
            className="bg-[#EEF0EF] rounded-[28px] shadow-2xl w-[330px] p-6 flex flex-col select-none"
          >
            {/* Title */}
            <p className="text-[13px] font-medium text-[#374151] mb-5">
              {manualMode ? "Enter time" : "Select time"}
            </p>

            {/* Digital Box + AM / PM */}
            {!manualMode ? (
              <div className="flex items-center justify-between gap-2 mb-7">
                <div className="flex items-center gap-2">
                  <button
                    type="button"
                    onClick={() => setMode("hour")}
                    className={`w-[86px] h-[72px] rounded-xl text-[44px] font-normal leading-none flex items-center justify-center transition ${
                      mode === "hour"
                        ? "bg-[#A8EFE2] text-[#0A2E25]"
                        : "bg-[#DCE2E6] text-[#111827]"
                    }`}
                  >
                    {hour12}
                  </button>

                  <span className="text-[40px] font-semibold text-[#111827] leading-none px-0.5">
                    :
                  </span>

                  <button
                    type="button"
                    onClick={() => setMode("minute")}
                    className={`w-[86px] h-[72px] rounded-xl text-[44px] font-normal leading-none flex items-center justify-center transition ${
                      mode === "minute"
                        ? "bg-[#A8EFE2] text-[#0A2E25]"
                        : "bg-[#DCE2E6] text-[#111827]"
                    }`}
                  >
                    {minute}
                  </button>
                </div>

                {/* Tombol AM / PM */}
                <div className="flex flex-col border border-[#6B7280] rounded-lg overflow-hidden w-[52px] h-[72px]">
                  <button
                    type="button"
                    onClick={() => handleSelectPeriod("AM")}
                    className={`flex-1 text-xs font-semibold tracking-wide transition ${
                      period === "AM"
                        ? "bg-[#C5D7E4] text-[#0F2942]"
                        : "bg-[#EEF0EF] text-[#1F2937] hover:bg-[#E2E8EC]"
                    }`}
                  >
                    AM
                  </button>
                  <div className="h-[1px] bg-[#6B7280]" />
                  <button
                    type="button"
                    onClick={() => handleSelectPeriod("PM")}
                    className={`flex-1 text-xs font-semibold tracking-wide transition ${
                      period === "PM"
                        ? "bg-[#C5D7E4] text-[#0F2942]"
                        : "bg-[#EEF0EF] text-[#1F2937] hover:bg-[#E2E8EC]"
                    }`}
                  >
                    PM
                  </button>
                </div>
              </div>
            ) : (
              <div className="flex items-start justify-between gap-2 mb-7">
                <div className="flex items-center gap-2">
                  <div className="flex flex-col">
                    <input
                      type="text"
                      inputMode="numeric"
                      value={hourInput}
                      onChange={handleHourInputChange}
                      className="w-[86px] h-[72px] rounded-xl bg-[#DCE2E6] focus:bg-[#A8EFE2] focus:text-[#0A2E25] text-[#111827] text-[44px] text-center outline-none"
                    />
                    <span className="text-xs text-[#374151] mt-1.5">Hour</span>
                  </div>
                  <span className="h-[72px] flex items-center text-[40px] font-semibold text-[#111827]">
                    :
                  </span>
                  <div className="flex flex-col">
                    <input
                      type="text"
                      inputMode="numeric"
                      value={minuteInput}
                      onChange={handleMinuteInputChange}
                      className="w-[86px] h-[72px] rounded-xl bg-[#DCE2E6] focus:bg-[#A8EFE2] focus:text-[#0A2E25] text-[#111827] text-[44px] text-center outline-none"
                    />
                    <span className="text-xs text-[#374151] mt-1.5">Minute</span>
                  </div>
                </div>

                {/* Tombol AM / PM */}
                <div className="flex flex-col border border-[#6B7280] rounded-lg overflow-hidden w-[52px] h-[72px]">
                  <button
                    type="button"
                    onClick={() => handleSelectPeriod("AM")}
                    className={`flex-1 text-xs font-semibold tracking-wide transition ${
                      period === "AM"
                        ? "bg-[#C5D7E4] text-[#0F2942]"
                        : "bg-[#EEF0EF] text-[#1F2937] hover:bg-[#E2E8EC]"
                    }`}
                  >
                    AM
                  </button>
                  <div className="h-[1px] bg-[#6B7280]" />
                  <button
                    type="button"
                    onClick={() => handleSelectPeriod("PM")}
                    className={`flex-1 text-xs font-semibold tracking-wide transition ${
                      period === "PM"
                        ? "bg-[#C5D7E4] text-[#0F2942]"
                        : "bg-[#EEF0EF] text-[#1F2937] hover:bg-[#E2E8EC]"
                    }`}
                  >
                    PM
                  </button>
                </div>
              </div>
            )}

            {/* Lingkaran Jam Analog */}
            {!manualMode && (
              <div className="flex justify-center mb-6">
                <div
                  ref={dialRef}
                  onMouseDown={(e) => {
                    setIsDragging(true);
                    updateFromPointer(e.clientX, e.clientY);
                  }}
                  onTouchStart={(e) => {
                    if (e.touches[0]) {
                      setIsDragging(true);
                      updateFromPointer(e.touches[0].clientX, e.touches[0].clientY);
                    }
                  }}
                  className="relative w-[228px] h-[228px] rounded-full bg-[#DCE2E6] flex items-center justify-center cursor-pointer touch-none"
                >
                  {/* Titik Pusat */}
                  <div className="w-2.5 h-2.5 rounded-full bg-[#135340] z-20 pointer-events-none" />

                  {/* Jarum Penunjuk */}
                  <div
                    style={{
                      width: `${len}px`,
                      transform: `rotate(${deg}deg)`,
                    }}
                    className="origin-left h-[2px] bg-[#135340] absolute left-1/2 top-1/2 z-10 pointer-events-none transition-transform duration-150"
                  />

                  {mode === "hour"
                    ? CLOCK_HOURS.map((h, idx) => {
                        const { x, y } = getPosition(idx, 12, 88);
                        const allowed = isSlotAllowed(h, minute, period);
                        const isSelected = hour12 === h;
                        return (
                          <button
                            key={h}
                            type="button"
                            disabled={!allowed}
                            onClick={(e) => {
                              e.stopPropagation();
                              handleSelectHour(h);
                            }}
                            style={{
                              transform: `translate(${x}px, ${y}px)`,
                            }}
                            className={`absolute w-9 h-9 rounded-full text-[15px] font-normal flex items-center justify-center z-20 transition ${
                              !allowed
                                ? "text-gray-400 cursor-not-allowed"
                                : isSelected
                                  ? "bg-[#135340] text-white font-medium shadow"
                                  : "text-[#111827] hover:bg-[#135340]/15"
                            }`}
                          >
                            {h}
                          </button>
                        );
                      })
                    : CLOCK_MINUTES.map((m, idx) => {
                        const { x, y } = getPosition(idx, 12, 88);
                        const allowed = isSlotAllowed(hour12, m, period);
                        const isSelected = minute === m;
                        return (
                          <button
                            key={m}
                            type="button"
                            disabled={!allowed}
                            onClick={(e) => {
                              e.stopPropagation();
                              handleSelectMinute(m);
                            }}
                            style={{
                              transform: `translate(${x}px, ${y}px)`,
                            }}
                            className={`absolute w-9 h-9 rounded-full text-[14px] font-normal flex items-center justify-center z-20 transition ${
                              !allowed
                                ? "text-gray-400 cursor-not-allowed"
                                : isSelected
                                  ? "bg-[#135340] text-white font-medium shadow"
                                  : "text-[#111827] hover:bg-[#135340]/15"
                            }`}
                          >
                            {m}
                          </button>
                        );
                      })}
                </div>
              </div>
            )}

            {/* Footer: Ikon Keyboard di kiri, Cancel & OK di kanan */}
            <div className="flex items-center justify-between pt-1">
              <button
                type="button"
                onClick={handleToggleManualMode}
                title={manualMode ? "Kembali ke jam analog" : "Input manual"}
                className="p-1.5 rounded-lg text-[#1F2937] hover:bg-black/5 transition"
              >
                <Icon
                  icon={manualMode ? "mdi:clock-time-four-outline" : "mdi:keyboard-outline"}
                  width={22}
                />
              </button>

              <div className="flex items-center gap-5">
                <button
                  type="button"
                  onClick={() => setOpen(false)}
                  className="text-sm font-medium text-[#135340] hover:opacity-75 transition"
                >
                  Cancel
                </button>
                <button
                  type="button"
                  onClick={handleConfirm}
                  className="text-sm font-semibold text-[#135340] hover:opacity-75 transition"
                >
                  OK
                </button>
              </div>
            </div>
          </div>
        </div>
      )}
    </div>
  );
}
