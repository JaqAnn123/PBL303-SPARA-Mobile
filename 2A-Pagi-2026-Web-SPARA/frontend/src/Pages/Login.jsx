import { useState } from "react";
import { Link, useNavigate } from "react-router-dom";
import { Icon } from "@iconify/react";
import axiosClient from "../axios";
import { useStateContext } from "../Contexts/context.jsx";
import logoGelap from "../assets/logo_gelap.png";
import "./Styles/Login.css";

export default function Login() {
  const { setToken, showToast } = useStateContext();
  const [nomorInduk, setNomorInduk] = useState("");
  const [password, setPassword] = useState("");
  const [idNumberError, setIdNumberError] = useState("");
  const [passwordError, setPasswordError] = useState("");
  const [showPassword, setShowPassword] = useState(false);
  const [isLoading, setIsLoading] = useState(false);
  const navigate = useNavigate();

  const handleParallax = (event) => {
    if (
      event.pointerType !== "mouse" ||
      window.matchMedia("(prefers-reduced-motion: reduce)").matches
    ) {
      return;
    }

    const bounds = event.currentTarget.getBoundingClientRect();
    const x = (event.clientX - bounds.left) / bounds.width - 0.5;
    const y = (event.clientY - bounds.top) / bounds.height - 0.5;
    event.currentTarget.style.setProperty("--parallax-far-x", `${x * -12}px`);
    event.currentTarget.style.setProperty("--parallax-far-y", `${y * -12}px`);
    event.currentTarget.style.setProperty("--parallax-near-x", `${x * 20}px`);
    event.currentTarget.style.setProperty("--parallax-near-y", `${y * 20}px`);
  };

  const resetParallax = (event) => {
    event.currentTarget.style.setProperty("--parallax-far-x", "0px");
    event.currentTarget.style.setProperty("--parallax-far-y", "0px");
    event.currentTarget.style.setProperty("--parallax-near-x", "0px");
    event.currentTarget.style.setProperty("--parallax-near-y", "0px");
  };

  const login = async (event) => {
    event.preventDefault();
    setIdNumberError("");
    setPasswordError("");
    setIsLoading(true);

    try {
      const { data } = await axiosClient.post("/login", {
        id_number: nomorInduk.trim(),
        password,
      });
      setToken(data.access_token);
      showToast(data.message, "green");
      navigate("/dashboard");
    } catch (error) {
      const message =
        error.response?.data?.message || "Login gagal. Silakan coba lagi.";
      const lowerMessage = message.toLowerCase();
      if (lowerMessage.startsWith("pengguna tidak ditemukan")) {
        setIdNumberError(message);
      } else if (lowerMessage.startsWith("kata sandi salah")) {
        setPasswordError(message);
      } else {
        showToast(message, "red");
      }
    } finally {
      setIsLoading(false);
    }
  };

  return (
    <main
      className="login-shell"
      onPointerMove={handleParallax}
      onPointerLeave={resetParallax}
    >
      <div className="login-atmosphere" aria-hidden="true">
        <span className="login-orbit login-orbit--one" />
        <span className="login-orbit login-orbit--two" />
        <span className="login-glow login-glow--top" />
        <span className="login-glow login-glow--bottom" />
        <span className="login-stars login-stars--one" />
        <span className="login-stars login-stars--two" />
      </div>

      {isLoading && (
        <div className="login-loading" role="status" aria-live="polite">
          <div className="login-loading-card">
            <span className="login-spinner" />
            <span>Sedang menyiapkan ruang Anda...</span>
          </div>
        </div>
      )}

      <section className="login-card">
        <aside className="login-brand-panel">
          <div className="login-brand-content">
            <div className="login-logo-frame">
              <img src={logoGelap} alt="Logo SPARA" />
            </div>
            <h1 className="login-brand-headline">
              Peminjaman ruang &amp; alat kampus, lebih mudah.
            </h1>
          </div>
        </aside>

        <div className="login-form-panel">
          <div className="login-form-heading">
            <span className="login-form-kicker">SELAMAT DATANG KEMBALI</span>
            <h2>Masuk ke akun</h2>
            <p>Masuk menggunakan akun Learning / LDAP Polibatam Anda untuk mengakses seluruh layanan peminjaman ruangan dan peralatan.</p>
          </div>

          <form className="login-form" onSubmit={login}>
            <label htmlFor="login-id">Nomor Induk</label>
            <div
              className={`login-input-wrap${idNumberError ? " login-input-wrap--error" : ""}`}
            >
              <Icon icon="ph:identification-card" width={20} aria-hidden="true" />
              <input
                id="login-id"
                name="id_number"
                type="text"
                inputMode="numeric"
                autoComplete="username"
                placeholder="Masukkan nomor induk"
                value={nomorInduk}
                onChange={(event) => {
                  setNomorInduk(event.target.value);
                  if (idNumberError) setIdNumberError("");
                }}
                disabled={isLoading}
                aria-invalid={Boolean(idNumberError)}
                aria-describedby={idNumberError ? "login-id-error" : undefined}
                required
              />
            </div>
            {idNumberError && (
              <p className="login-field-error" id="login-id-error" role="alert">
                {idNumberError}
              </p>
            )}

            <label htmlFor="login-password">Kata Sandi</label>
            <div
              className={`login-input-wrap${passwordError ? " login-input-wrap--error" : ""}`}
            >
              <Icon icon="ph:lock-key" width={20} aria-hidden="true" />
              <input
                id="login-password"
                name="password"
                type={showPassword ? "text" : "password"}
                autoComplete="current-password"
                placeholder="Masukkan kata sandi"
                value={password}
                onChange={(event) => {
                  setPassword(event.target.value);
                  if (passwordError) setPasswordError("");
                }}
                disabled={isLoading}
                aria-invalid={Boolean(passwordError)}
                aria-describedby={
                  passwordError ? "login-password-error" : undefined
                }
                required
              />
              <button
                className="login-password-toggle"
                type="button"
                onClick={() => setShowPassword((visible) => !visible)}
                aria-label={showPassword ? "Sembunyikan kata sandi" : "Tampilkan kata sandi"}
                aria-pressed={showPassword}
              >
                <Icon
                  icon={showPassword ? "ph:eye-slash" : "ph:eye"}
                  width={19}
                />
              </button>
            </div>
            {passwordError && (
              <p
                className="login-field-error"
                id="login-password-error"
                role="alert"
              >
                {passwordError}
              </p>
            )}

            <button className="login-submit" type="submit" disabled={isLoading}>
              {isLoading ? (
                <>
                  <span className="login-button-spinner" />
                  Memeriksa akun...
                </>
              ) : (
                <>
                  Masuk ke SPARA
                  <Icon icon="ph:arrow-up-right-bold" width={18} />
                </>
              )}
            </button>
          </form>

          <div className="login-register">
            <span>Belum memiliki akun?</span>
            <Link to="/register">Daftar sekarang</Link>
          </div>
          <p className="login-security-note">
            <Icon icon="ph:shield-check" width={15} />
            Akses aman untuk komunitas kampus
          </p>
        </div>
      </section>
    </main>
  );
}
