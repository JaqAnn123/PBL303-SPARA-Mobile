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
      showToast(message, "red");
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
            <p>Gunakan nomor induk dan kata sandi Anda untuk melanjutkan.</p>
          </div>

          <form className="login-form" onSubmit={login}>
            <label htmlFor="login-id">Nomor Induk</label>
            <div className="login-input-wrap">
              <Icon icon="ph:identification-card" width={20} aria-hidden="true" />
              <input
                id="login-id"
                name="id_number"
                type="text"
                inputMode="numeric"
                autoComplete="username"
                placeholder="Masukkan nomor induk"
                value={nomorInduk}
                onChange={(event) => setNomorInduk(event.target.value)}
                disabled={isLoading}
                required
              />
            </div>

            <label htmlFor="login-password">Kata Sandi</label>
            <div className="login-input-wrap">
              <Icon icon="ph:lock-key" width={20} aria-hidden="true" />
              <input
                id="login-password"
                name="password"
                type={showPassword ? "text" : "password"}
                autoComplete="current-password"
                placeholder="Masukkan kata sandi"
                value={password}
                onChange={(event) => setPassword(event.target.value)}
                disabled={isLoading}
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
