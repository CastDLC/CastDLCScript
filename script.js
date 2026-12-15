/* Базовые настройки */
* { margin: 0; padding: 0; box-sizing: border-box; font-family: 'Manrope', sans-serif; -webkit-font-smoothing: antialiased; }
body { background-color: #050508; color: #fff; line-height: 1.6; overflow-x: hidden; position: relative; }

/* Частицы */
#particles, #particles-dl { position: fixed; top: 0; left: 0; width: 100%; height: 100%; z-index: -1; pointer-events: none; }

/* Градиенты */
.bg-glow { position: absolute; border-radius: 50%; filter: blur(120px); z-index: -2; opacity: 0.3; pointer-events: none; }
.glow-1 { top: -10%; left: -10%; width: 600px; height: 600px; background: #7a4dff; animation: float 10s infinite alternate; }
.glow-2 { top: 40%; right: -10%; width: 500px; height: 500px; background: #4da6ff; opacity: 0.2; animation: float 12s infinite alternate-reverse; }
@keyframes float { 0% { transform: translate(0, 0); } 100% { transform: translate(30px, 30px); } }

/* Навигация */
.navbar { display: flex; justify-content: space-between; align-items: center; padding: 20px 50px; position: fixed; width: 100%; top: 0; background: rgba(5, 5, 8, 0.6); backdrop-filter: blur(24px); z-index: 1000; border-bottom: 1px solid rgba(255, 255, 255, 0.05); }
.logo { font-size: 22px; font-weight: 800; color: #fff; }
.nav-links { list-style: none; display: flex; gap: 25px; align-items: center; }
.nav-links a { color: #a0a0a5; text-decoration: none; font-weight: 600; font-size: 14px; transition: color 0.3s, transform 0.2s; }
.nav-links a:hover { color: #fff; transform: translateY(-2px); }

.lang-btn { background: rgba(255,255,255,0.05); padding: 6px 14px; border-radius: 8px; font-weight: 800; font-size: 12px; border: 1px solid rgba(255,255,255,0.1); color: #fff !important; cursor: pointer; transition: 0.2s; }
.lang-btn:hover { background: rgba(255,255,255,0.15); }

.btn-nav { background: #fff; color: #000 !important; padding: 10px 24px; border-radius: 100px; font-weight: 800; transition: 0.3s; }
.btn-nav:hover { transform: scale(1.05) translateY(-2px); box-shadow: 0 4px 15px rgba(255, 255, 255, 0.3); }
.btn-discord-nav { background: #5865F2; color: #fff !important; padding: 10px 24px; border-radius: 100px; font-weight: 800; transition: 0.3s; }
.btn-discord-nav:hover { background: #4752C4; transform: translateY(-2px) scale(1.05); }

/* Главный экран */
.hero { padding: 180px 20px 100px; text-align: center; position: relative; z-index: 2; }
.hero-content { max-width: 800px; margin: 0 auto; }
.badge { display: inline-block; padding: 8px 18px; border-radius: 100px; font-size: 13px; font-weight: 800; margin-bottom: 24px; border: 1px solid transparent; }
.hero-content h1 { font-size: 72px; font-weight: 800; line-height: 1.1; letter-spacing: -2px; margin-bottom: 24px; background: linear-gradient(to bottom, #fff 60%, #888 100%); -webkit-background-clip: text; -webkit-text-fill-color: transparent; }
.hero-content p { font-size: 18px; color: #a0a0a5; margin-bottom: 40px; max-width: 600px; margin-left: auto; margin-right: auto; }

.buttons { display: flex; justify-content: center; gap: 16px; flex-wrap: wrap; align-items: center; }
.btn-primary { background: #fff; color: #000; padding: 16px 36px; border-radius: 12px; font-size: 16px; font-weight: 800; text-decoration: none; transition: 0.3s; display: inline-flex; align-items: center; justify-content: center; height: 56px; }
.btn-primary:hover { transform: scale(1.05) translateY(-3px); box-shadow: 0 0 30px rgba(163, 122, 255, 0.6); }
.btn-discord { background: #5865F2; color: #fff; padding: 16px 36px; border-radius: 12px; font-size: 16px; font-weight: 800; text-decoration: none; transition: 0.3s; display: inline-flex; align-items: center; justify-content: center; height: 56px; }
.btn-discord:hover { background: #4752C4; transform: scale(1.05) translateY(-3px); }

/* Кнопка Real */
.btn-real-inline { display: inline-flex; align-items: center; justify-content: center; background: linear-gradient(135deg, #a37aff, #7a4dff); color: #fff !important; padding: 0 28px; height: 56px; border-radius: 12px; font-weight: 800; text-decoration: none; font-size: 16px; box-shadow: 0 0 20px rgba(163, 122, 255, 0.3); transition: 0.3s; }
.btn-real-inline:hover { transform: translateY(-2px) scale(1.05); box-shadow: 0 0 30px rgba(163, 122, 255, 0.8); background: linear-gradient(135deg, #b58cff, #8c5cff); }

/* Секции */
.section-header { text-align: center; margin-bottom: 60px; }
.section-header h2 { font-size: 42px; font-weight: 800; margin-bottom: 12px; color: #fff; }
.section-header p { color: #a0a0a5; font-size: 18px; }

.features { padding: 100px 50px; max-width: 1200px; margin: 0 auto; }
.glass-grid { display: grid; grid-template-columns: repeat(2, 1fr); gap: 24px; }
.glass-card { background: rgba(255, 255, 255, 0.03); border: 1px solid rgba(255, 255, 255, 0.05); border-radius: 24px; padding: 40px; backdrop-filter: blur(20px); transition: 0.4s; }
.glass-card:hover { background: rgba(255, 255, 255, 0.05); border-color: rgba(163, 122, 255, 0.3); transform: translateY(-5px) scale(1.02); }
.glass-card.large { grid-column: span 2; background: linear-gradient(135deg, rgba(255, 255, 255, 0.05) 0%, rgba(255, 255, 255, 0.01) 100%); border: 1px solid rgba(255, 255, 255, 0.1); }
.icon-wrap { width: 52px; height: 52px; background: rgba(255, 255, 255, 0.05); border: 1px solid rgba(255, 255, 255, 0.1); border-radius: 16px; display: flex; align-items: center; justify-content: center; font-size: 24px; margin-bottom: 24px; }
.glass-card h3 { font-size: 22px; font-weight: 800; margin-bottom: 12px; color: #fff; }
.glass-card p { color: #a0a0a5; font-size: 15px; }

/* Демо галерея */
.demo-section { padding: 100px 50px; max-width: 1100px; margin: 0 auto; }
.demo-container { display: flex; justify-content: center; }
.demo-gallery { display: grid; grid-template-columns: repeat(2, 1fr); gap: 24px; width: 100%; }
.demo-image-wrapper { width: 100%; border-radius: 16px; overflow: hidden; border: 1px solid rgba(255, 255, 255, 0.1); box-shadow: 0 20px 50px rgba(0, 0, 0, 0.5); transition: 0.3s; }
.demo-image-wrapper:hover { transform: scale(1.02); }
.demo-image { width: 100%; height: auto; display: block; }

/* Таймлайн */
.changelog { padding: 100px 50px; max-width: 900px; margin: 0 auto; }
.timeline { position: relative; padding-left: 30px; }
.timeline::before { content: ''; position: absolute; left: 0; top: 0; bottom: 0; width: 2px; background: rgba(255, 255, 255, 0.1); }
.timeline-item { position: relative; margin-bottom: 40px; }
.timeline-dot { position: absolute; left: -35px; top: 24px; width: 12px; height: 12px; border-radius: 50%; background: #a37aff; box-shadow: 0 0 10px rgba(163, 122, 255, 0.5); z-index: 2; }
.timeline-content { padding: 30px; border-radius: 20px; }
.timeline-date { font-size: 12px; font-weight: 800; margin-bottom: 8px; text-transform: uppercase; letter-spacing: 1px; }
.timeline-content h4 { font-size: 20px; font-weight: 800; margin-bottom: 8px; color: #fff; }
.timeline-content p { color: #a0a0a5; font-size: 15px; }

/* Установка */
.install { padding: 100px 50px; max-width: 1200px; margin: 0 auto; }
.steps-grid { display: grid; grid-template-columns: repeat(3, 1fr); gap: 24px; }
.step { padding: 30px; border-radius: 20px; }
.step-num { width: 40px; height: 40px; background: #a37aff; color: #fff; border-radius: 12px; display: flex; align-items: center; justify-content: center; font-weight: 800; font-size: 18px; margin-bottom: 20px; }
.step h3 { font-size: 18px; font-weight: 800; margin-bottom: 10px; color: #fff; }
.step p { color: #a0a0a5; font-size: 15px; }
.step code { background: rgba(255, 255, 255, 0.1); padding: 2px 8px; border-radius: 6px; font-family: monospace; color: #fff; }

/* Подвал */
footer { padding: 60px; background: rgba(5, 5, 8, 0.8); border-top: 1px solid rgba(255, 255, 255, 0.05); text-align: center; }
.footer-logo { font-size: 22px; font-weight: 800; color: #fff; margin-bottom: 16px; }
footer p { color: #555; font-size: 14px; }

/* Анимации */
.reveal { opacity: 1; transform: translateY(0); transition: 0.8s; }
body.js-enabled .reveal { opacity: 0; transform: translateY(40px); }
body.js-enabled .reveal.active { opacity: 1; transform: translateY(0); }

/* Страница скачивания */
.download-page { min-height: 100vh; display: flex; align-items: center; justify-content: center; overflow-y: auto; position: relative; padding: 40px 20px; }
.bg-text { position: absolute; top: 50%; left: 50%; transform: translate(-50%, -50%); font-size: 20vw; font-weight: 800; color: rgba(255, 255, 255, 0.02); letter-spacing: -5px; white-space: nowrap; z-index: 1; pointer-events: none; }
.bottom-gradient { position: absolute; bottom: 0; left: 0; width: 100%; height: 50vh; background: linear-gradient(to top, #000000 0%, transparent 100%); z-index: 2; pointer-events: none; }
.download-center { position: relative; z-index: 10; display: flex; flex-direction: column; align-items: center; width: 100%; max-width: 800px; }

/* Предупреждение */
.warning-box { display: flex; align-items: center; gap: 12px; background: rgba(255, 170, 0, 0.1); border: 1px solid rgba(255, 170, 0, 0.3); border-radius: 12px; padding: 15px 20px; margin-bottom: 30px; width: 100%; max-width: 600px; }
.warning-icon { font-size: 24px; }
.warning-box p { color: #ffaa00; font-size: 13px; line-height: 1.4; margin: 0; }

/* Карточки скачивания */
.download-title { font-size: 32px; font-weight: 800; color: #fff; margin-bottom: 30px; text-align: center; }
.download-options { display: flex; gap: 20px; justify-content: center; flex-wrap: wrap; margin-bottom: 30px; width: 100%; }
.download-card { width: 280px; padding: 30px; text-align: center; border-radius: 20px; background: rgba(255, 255, 255, 0.03); border: 1px solid rgba(255, 255, 255, 0.05); transition: 0.3s; }
.download-card:hover { transform: translateY(-5px); border-color: rgba(163, 122, 255, 0.3); }
.download-card .icon-wrap { font-size: 36px; width: 70px; height: 70px; margin: 0 auto 15px; background: rgba(255, 255, 255, 0.05); border-radius: 18px; }
.download-card h3 { color: #fff; font-size: 20px; margin-bottom: 8px; }
.download-card p { color: #888; font-size: 13px; margin-bottom: 20px; }
.btn-download-main { display: block; width: 100%; padding: 15px; font-size: 16px; font-weight: 800; border-radius: 12px; text-decoration: none; transition: 0.3s; border: none; }
.btn-lua { background: #7a4dff; color: #fff; box-shadow: 0 0 20px rgba(122, 77, 255, 0.3); }
.btn-lua:hover { background: #9666ff; transform: scale(1.02); }
.btn-external { background: #fff; color: #000; }
.btn-external:hover { background: #f0f0f0; transform: scale(1.02); }
.download-hint { display: block; margin-top: 15px; font-size: 12px; color: #555; }

.status-badge.unavailable { background: rgba(255, 100, 100, 0.15); color: #ff6464; border: 1px solid rgba(255, 100, 100, 0.3); padding: 10px; border-radius: 10px; font-weight: 800; font-size: 14px; margin-bottom: 15px; }

.real-section { margin: 20px 0; display: flex; align-items: center; gap: 15px; }
.real-section p { color: #888; font-size: 14px; }
.real-section .btn-real-inline { height: 44px; padding: 0 20px; font-size: 14px; border-radius: 10px; }

.back-link { color: #888; text-decoration: none; font-size: 14px; transition: 0.3s; margin-top: 10px; }
.back-link:hover { color: #fff; }

/* =========================================
   АДАПТИВ И МОБИЛЬНАЯ ВЕРСИЯ
   ========================================= */
@media (max-width: 768px) {
    .navbar { padding: 20px; }
    .nav-links { display: none; }
    .hero-content h1 { font-size: 48px; }
    .glass-grid { grid-template-columns: 1fr; }
    .glass-card.large { grid-column: span 1; }
    .steps-grid { grid-template-columns: 1fr; }
    .features, .changelog, .install { padding: 60px 20px; }
    .bg-text { font-size: 30vw; }

    .demo-gallery { grid-template-columns: 1fr; }

    .download-page {
        align-items: flex-start !important;
        padding-top: 80px !important;
        padding-bottom: 40px !important;
        height: auto !important;
        min-height: 100vh;
    }

    .download-options { flex-direction: column; align-items: center; }
    .download-card { width: 100%; max-width: 320px; }

    /* СКРЫВАЕМ EXTERNAL НА МОБИЛЬНЫХ */
    .external-card { display: none !important; }

    .real-section { flex-direction: column; gap: 10px; }
    .real-section .btn-real-inline { width: 100%; max-width: 200px; }
}
