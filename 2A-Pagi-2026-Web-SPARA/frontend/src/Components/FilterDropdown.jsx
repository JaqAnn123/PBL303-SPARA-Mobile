import { useState } from "react";
import { Icon } from "@iconify/react";

const FilterDropdown = ({
  label,
  icon,
  options,
  value,
  onChange,
  disabled = false,
  isPic = false,
}) => {
  const [open, setOpen] = useState(false);
  const normalizedOptions = options.map((option) =>
    typeof option === "string"
      ? { value: option, label: option }
      : option,
  );
  const selectedOption = normalizedOptions.find(
    (option) => option.value === value,
  );

  return (
    <div className="relative">
      <button
        type="button"
        disabled={disabled}
        onClick={() => setOpen((current) => !current)}
        className={`flex items-center gap-2 border rounded-full px-4 py-1.5 text-[13px] font-semibold transition shadow-sm ${
          disabled
            ? "border-[#c9e2da] text-[#a4c5bb] bg-white cursor-not-allowed"
            : value
              ? "border-[#126A64] text-white bg-[#126A64]"
              : isPic
                ? "border-[#c9e2da] text-[#126A64] bg-white hover:bg-[#e8f5f1]"
                : "border-[#20A99A]/50 text-[#126A64] bg-white hover:bg-[#E6F4F2]"
        }`}
      >
        <Icon icon={icon} width={14} />
        {selectedOption?.label || label}
        <Icon
          icon={open ? "mdi:chevron-up" : "mdi:chevron-down"}
          width={14}
        />
      </button>

      {open && (
        <div
          className={`absolute top-full mt-1 left-0 z-30 bg-white border ${
            isPic ? "border-[#c9e2da]" : "border-[#E6E0D4]"
          } rounded-2xl shadow-xl min-w-[180px] py-1 overflow-hidden`}
        >
          {value && (
            <button
              type="button"
              onClick={() => {
                onChange(null);
                setOpen(false);
              }}
              className="w-full text-left px-4 py-2 text-[12px] text-red-400 hover:bg-red-50 flex items-center gap-2"
            >
              <Icon icon="mdi:close-circle" width={13} />
              Hapus filter
            </button>
          )}
          {normalizedOptions.map((option) => (
            <button
              key={option.value}
              type="button"
              onClick={() => {
                onChange(option.value);
                setOpen(false);
              }}
              className={`w-full text-left px-4 py-2 text-[12px] ${
                isPic ? "hover:bg-[#e8f5f1]" : "hover:bg-[#E6F4F2]"
              } ${
                value === option.value
                  ? "text-[#126A64] font-bold"
                  : "text-gray-700"
              }`}
            >
              {option.label}
            </button>
          ))}
        </div>
      )}
    </div>
  );
};

export default FilterDropdown;
