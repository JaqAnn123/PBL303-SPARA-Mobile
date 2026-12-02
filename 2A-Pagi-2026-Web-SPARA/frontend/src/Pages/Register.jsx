import { useCallback, useEffect, useState } from "react";
import { Link, useNavigate } from "react-router-dom";
import { Icon } from "@iconify/react";
import axiosClient from "../axios";
import { useStateContext } from "../Contexts/context.jsx";
import "./Styles/Register.css";

const registerSteps = [
  {
    label: "Identitas",
    title: "Data diri",
    description: "Masukkan NIM dan nama lengkap sesuai data kampus.",
  },
  {
    label: "Kontak",
    title: "Kontak & program studi",
    description: "Isi kontak aktif, lalu pilih departemen dan program studi.",
  },
  {
    label: "Akun",
    title: "Buat kata sandi",
    description: "Gunakan kata sandi minimal 8 karakter untuk mengamankan akun.",
  },
];

export default function Register() {
  const { showToast } = useStateContext();
  const navigate = useNavigate();
  const [step, setStep] = useState(1);
  const [idNumber, setIdNumber] = useState("");
  const [name, setName] = useState("");
  const [email, setEmail] = useState("");
  const [phoneNumber, setPhoneNumber] = useState("");
  const [departmentName, setDepartmentName] = useState("");
  const [studyProgramId, setStudyProgramId] = useState("");
  const [password, setPassword] = useState("");
  const [passwordConfirmation, setPasswordConfirmation] = useState("");
  const [isLoading, setIsLoading] = useState(false);
  const [studyPrograms, setStudyPrograms] = useState([]);
  const [programsStatus, setProgramsStatus] = useState("loading");
  const [programsError, setProgramsError] = useState("");

  const loadStudyPrograms = useCallback(() => {
    axiosClient
      .get("/get-program-studi")
      .then(({ data }) => {
        if (!Array.isArray(data?.data) || data.data.length === 0) {
          throw new Error("Daftar program studi belum tersedia.");
        }

        setStudyPrograms(data.data);
        setProgramsStatus("success");
        setProgramsError("");
      })
      .catch((error) => {
        setProgramsError(
          error.response?.data?.message ||
            error.message ||
            "Gagal memuat program studi. Silakan coba lagi.",
        );
        setProgramsStatus("error");
      });
  }, []);

  useEffect(() => {
    loadStudyPrograms();
  }, [loadStudyPrograms]);

  const departments = [
    ...new Set(studyPrograms.map((program) => program.department_name)),
  ];
  const filteredPrograms = studyPrograms.filter(
    (program) => program.department_name === departmentName,
  );
  const passwordMismatch =
    passwordConfirmation.length > 0 && password !== passwordConfirmation;

  const submitRegistration = async (event) => {
    event.preventDefault();

    if (step < registerSteps.length) {
      setStep((currentStep) => currentStep + 1);
      return;
    }

    if (password !== passwordConfirmation) {
      showToast("Konfirmasi kata sandi belum sama.", "red");
      return;
    }

    setIsLoading(true);

    try {
      const { data } = await axiosClient.post("/register", {
        id_number: idNumber.trim(),
        name: name.trim(),
        email: email.trim(),
        phone_number: phoneNumber.trim(),
        study_program_id: Number(studyProgramId),
        password,
        password_confirmation: passwordConfirmation,
      });
      showToast(data.message || "Pendaftaran berhasil. Silakan masuk.", "green");
      navigate("/login");
    } catch (error) {
      showToast(
        error.response?.data?.message ||
          "Pendaftaran gagal. Periksa kembali data Anda.",
        "red",
      );
    } finally {
      setIsLoading(false);
    }
  };

  return (
    <main className="register-shell">
      <section
        className="register-dialog"
        role="dialog"
        aria-modal="true"
        aria-labelledby="register-title"
      >
        <header className="register-modal-header">
          <div>
            <h1 id="register-title">Buat akun</h1>
            <p className="register-intro">
              Lengkapi tiga langkah singkat untuk mulai menggunakan SPARA.
            </p>
          </div>
          <Link
            className="register-close"
            to="/login"
            aria-label="Tutup pendaftaran"
          >
            <Icon icon="ph:x-bold" width={18} />
          </Link>
        </header>

        <div className="register-stepper" aria-label={`Langkah ${step} dari 3`}>
          {registerSteps.map((item, index) => {
            const stepNumber = index + 1;
            const isComplete = step > stepNumber;
            const isCurrent = step === stepNumber;

            return (
              <div className="register-step-segment" key={item.label}>
                <div
                  className={`register-step-indicator${isCurrent ? " is-current" : ""}${isComplete ? " is-complete" : ""}`}
                  aria-current={isCurrent ? "step" : undefined}
                >
                  <span className="register-step-number">
                    {isComplete ? (
                      <Icon icon="ph:check-bold" width={13} />
                    ) : (
                      stepNumber
                    )}
                  </span>
                  <span className="register-step-label">{item.label}</span>
                </div>
                {index < registerSteps.length - 1 && (
                  <span
                    className={`register-step-connector${isComplete ? " is-complete" : ""}`}
                    aria-hidden="true"
                  />
                )}
              </div>
            );
          })}
        </div>

        <form className="register-form" onSubmit={submitRegistration}>
          <div className="register-step-panel" key={step} aria-live="polite">
            <div className="register-step-heading">
              <h2>{registerSteps[step - 1].title}</h2>
              <p>{registerSteps[step - 1].description}</p>
            </div>

            {step === 1 && (
              <div className="register-fields-grid">
                <label className="register-field" htmlFor="register-id">
                  <span>NIM</span>
                  <span className="register-input-wrap">
                    <Icon icon="ph:identification-card" aria-hidden="true" />
                    <input
                      id="register-id"
                      name="id_number"
                      type="text"
                      inputMode="numeric"
                      autoComplete="username"
                      placeholder="Masukkan NIM"
                      value={idNumber}
                      onChange={(event) => setIdNumber(event.target.value)}
                      disabled={isLoading}
                      required
                    />
                  </span>
                </label>

                <label className="register-field" htmlFor="register-name">
                  <span>Nama lengkap</span>
                  <span className="register-input-wrap">
                    <Icon icon="ph:user" aria-hidden="true" />
                    <input
                      id="register-name"
                      name="name"
                      type="text"
                      autoComplete="name"
                      placeholder="Masukkan nama lengkap"
                      value={name}
                      onChange={(event) => setName(event.target.value)}
                      disabled={isLoading}
                      required
                    />
                  </span>
                </label>
              </div>
            )}

            {step === 2 && (
              <div className="register-fields-grid">
                <label className="register-field" htmlFor="register-email">
                  <span>Email</span>
                  <span className="register-input-wrap">
                    <Icon icon="ph:envelope-simple" aria-hidden="true" />
                    <input
                      id="register-email"
                      name="email"
                      type="email"
                      autoComplete="email"
                      placeholder="nama@email.com"
                      value={email}
                      onChange={(event) => setEmail(event.target.value)}
                      disabled={isLoading}
                      required
                    />
                  </span>
                </label>

                <label className="register-field" htmlFor="register-phone">
                  <span>Nomor telepon</span>
                  <span className="register-input-wrap">
                    <Icon icon="ph:phone" aria-hidden="true" />
                    <input
                      id="register-phone"
                      name="phone_number"
                      type="tel"
                      inputMode="tel"
                      autoComplete="tel"
                      placeholder="Nomor yang aktif"
                      value={phoneNumber}
                      onChange={(event) => setPhoneNumber(event.target.value)}
                      disabled={isLoading}
                      required
                    />
                  </span>
                </label>

                <label className="register-field" htmlFor="register-department">
                  <span>Departemen</span>
                  <span className="register-input-wrap">
                    <Icon icon="ph:buildings" aria-hidden="true" />
                    <select
                      id="register-department"
                      name="department"
                      value={departmentName}
                      onChange={(event) => {
                        setDepartmentName(event.target.value);
                        setStudyProgramId("");
                      }}
                      disabled={isLoading || programsStatus !== "success"}
                      required
                    >
                      <option value="">
                        {programsStatus === "loading"
                          ? "Memuat departemen..."
                          : "Pilih departemen"}
                      </option>
                      {departments.map((department) => (
                        <option key={department} value={department}>
                          {department}
                        </option>
                      ))}
                    </select>
                    <Icon
                      className="register-select-chevron"
                      icon="ph:caret-down"
                      aria-hidden="true"
                    />
                  </span>
                </label>

                <label className="register-field" htmlFor="register-program">
                  <span>Program studi</span>
                  <span className="register-input-wrap">
                    <Icon icon="ph:student" aria-hidden="true" />
                    <select
                      id="register-program"
                      name="study_program_id"
                      value={studyProgramId}
                      onChange={(event) => setStudyProgramId(event.target.value)}
                      disabled={
                        isLoading ||
                        programsStatus !== "success" ||
                        !departmentName
                      }
                      required
                    >
                      <option value="">Pilih program studi</option>
                      {filteredPrograms.map((program) => (
                        <option
                          key={program.study_program_id}
                          value={program.study_program_id}
                        >
                          {program.study_program_name}
                        </option>
                      ))}
                    </select>
                    <Icon
                      className="register-select-chevron"
                      icon="ph:caret-down"
                      aria-hidden="true"
                    />
                  </span>
                </label>

                {programsStatus === "error" && (
                  <div className="register-program-error" role="alert">
                    <Icon icon="ph:warning-circle" width={18} />
                    <span>{programsError}</span>
                    <button
                      type="button"
                      onClick={() => {
                        setProgramsStatus("loading");
                        setProgramsError("");
                        loadStudyPrograms();
                      }}
                      disabled={isLoading}
                    >
                      {programsStatus === "loading" ? "Memuat..." : "Coba lagi"}
                    </button>
                  </div>
                )}
              </div>
            )}

            {step === 3 && (
              <div className="register-fields-grid">
                <label className="register-field" htmlFor="register-password">
                  <span>Kata sandi</span>
                  <span className="register-input-wrap">
                    <Icon icon="ph:lock-key" aria-hidden="true" />
                    <input
                      id="register-password"
                      name="password"
                      type="password"
                      autoComplete="new-password"
                      placeholder="Minimal 8 karakter"
                      value={password}
                      onChange={(event) => setPassword(event.target.value)}
                      minLength={8}
                      disabled={isLoading}
                      required
                    />
                  </span>
                  <span className="register-field-hint">
                    Gunakan minimal 8 karakter.
                  </span>
                </label>

                <label
                  className="register-field"
                  htmlFor="register-password-confirmation"
                >
                  <span>Konfirmasi kata sandi</span>
                  <span
                    className={`register-input-wrap${passwordMismatch ? " has-error" : ""}`}
                  >
                    <Icon icon="ph:lock-key" aria-hidden="true" />
                    <input
                      id="register-password-confirmation"
                      name="password_confirmation"
                      type="password"
                      autoComplete="new-password"
                      placeholder="Ulangi kata sandi"
                      value={passwordConfirmation}
                      onChange={(event) =>
                        setPasswordConfirmation(event.target.value)
                      }
                      minLength={8}
                      disabled={isLoading}
                      required
                      aria-invalid={passwordMismatch}
                    />
                  </span>
                  {passwordMismatch && (
                    <span className="register-field-error" role="alert">
                      Kata sandi belum sama.
                    </span>
                  )}
                </label>
              </div>
            )}
          </div>

          <div className="register-actions">
            {step > 1 && (
              <button
                className="register-back-button"
                type="button"
                onClick={() => setStep((currentStep) => currentStep - 1)}
                disabled={isLoading}
              >
                <Icon icon="ph:arrow-left" width={17} />
                Kembali
              </button>
            )}
            <button
              className="register-next-button"
              type="submit"
              disabled={
                isLoading ||
                (step === 2 && programsStatus !== "success")
              }
            >
              {isLoading ? (
                <>
                  <span className="register-button-spinner" />
                  Membuat akun...
                </>
              ) : step === registerSteps.length ? (
                <>
                  Buat akun
                  <Icon icon="ph:check-circle" width={18} />
                </>
              ) : (
                <>
                  Lanjut
                  <Icon icon="ph:arrow-right" width={18} />
                </>
              )}
            </button>
          </div>
        </form>

        <footer className="register-modal-footer">
          <span>Sudah memiliki akun?</span>
          <Link to="/login">Masuk di sini</Link>
        </footer>
      </section>
    </main>
  );
}
