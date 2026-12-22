document.body.classList.add('js-enabled');

const translations = {
    ru: {
        nav_features: "Возможности",
        nav_demo: "Интерфейс",
        nav_changelog: "Обновления",
        nav_install: "Установка",
        nav_download: "Скачать",
        badge: "Release · v1.3.0",
        hero_title: "Не просто скрипт.<br>Это твой арсенал.",
        hero_sub: "Аимбот, ESP, Fly, Noclip и многое другое. Всё в одном месте, с удобным меню и умными биндами.",
        btn_download: "Скачать",
        btn_discord: "Наш Discord",
        btn_real: "Real",
        feat_title: "Что внутри?",
        feat_sub: "Функции, которые дают преимущество и не ломают игру.",
        f1_title: "Аимбот, Silent Aim и NPC Switch",
        f1_desc: "Silent Aim и Aimbot работают на NPC и ботах. Настрой FOV, приоритеты, предсказание.",
        f2_title: "ESP и 3D Box",
        f2_desc: "Рамки, 3D-боксы, скелетон, радар, стрелки, HP и дистанция. Работает и на NPC.",
        f3_title: "Fly и Noclip",
        f3_desc: "Свободный полёт с регулировкой скорости и отключением коллизии.",
        f4_title: "Безопасность",
        f4_desc: "External-версия не внедряется в процесс. Античит (Hyperion) не видит твою активность.",
        demo_title: "Наш интерфейс",
        demo_sub: "Так выглядит меню CastDLC в игре.",
        changelog_title: "История версий",
        ch1_date: "ПАТЧ 1.3.0",
        ch1_title: "Версия 1.3.0 (Патч)",
        ch1_desc: "• Добавлен NPC Switch<br>• WH (ESP), Aimbot и Silent Aim теперь работают на NPC и ботах",
        ch2_date: "ОБНОВЛЕНИЕ 1.2.0",
        ch2_title: "Версия 1.2.0 (Обновление)",
        ch2_desc: "• Переделан лаунчер<br>• Добавлен Silent Aim<br>• Добавлен 3D Box ESP<br>• Wallbang пока не работает<br>• Обновлён под новые оффсеты<br>• Fullbright, Анти-флинг, Анти-АФК<br>• ESP: стрелки, радар, скелетон<br>• Конфиги и автосохранение",
        install_title: "Как установить",
        st1_title: "Скачайте файл",
        st1_desc: "Нажмите кнопку скачивания, чтобы сохранить скрипт <code>.lua</code> или <code>.exe</code>",
        st2_title: "Откройте",
        st2_desc: "Для Lua: откройте инжектор. Для External: запустите <code>CastDLC-Launcher.exe</code>.",
        st3_title: "Запустите",
        st3_desc: "Вставьте код и нажмите <b>Execute</b> (или запустите лаунчер).",
        footer: "&copy; 2026 CastDLC. Все права защищены.",
        warning: "<b>Внимание!</b> Использование читов нарушает правила Roblox. Мы не несем ответственности за возможные блокировки аккаунта. Используйте на свой страх и риск.",
        dl_title: "Выберите версию",
        dl_lua_desc: "Для инжекторов (Xeno, Delta, Solara)",
        dl_lua_btn: "Скачать .lua",
        dl_ext_desc: "Отдельное приложение (ESP и Fly)",
        dl_ext_btn: "Скачать .exe",
        dl_real_text: "Рекомендуемый инжектор:",
        back: "← Вернуться на главную"
    },
    en: {
        nav_features: "Features",
        nav_demo: "Interface",
        nav_changelog: "Updates",
        nav_install: "Installation",
        nav_download: "Download",
        badge: "Release · v1.3.0",
        hero_title: "Not just a script.<br>It's your arsenal.",
        hero_sub: "Aimbot, ESP, Fly, Noclip and much more. All in one place, with a convenient menu and smart binds.",
        btn_download: "Download",
        btn_discord: "Our Discord",
        btn_real: "Real",
        feat_title: "What's inside?",
        feat_sub: "Features that give an advantage and don't break the game.",
        f1_title: "Aimbot, Silent Aim & NPC Switch",
        f1_desc: "Silent Aim and Aimbot work on NPCs and bots. Adjust FOV, priorities, prediction.",
        f2_title: "ESP & 3D Box",
        f2_desc: "Boxes, 3D-boxes, skeleton, radar, arrows, HP and distance. Also works on NPCs.",
        f3_title: "Fly & Noclip",
        f3_desc: "Free flight with speed adjustment and collision disabled.",
        f4_title: "Security",
        f4_desc: "External version does not inject into the process. Anti-cheat (Hyperion) does not see your activity.",
        demo_title: "Our Interface",
        demo_sub: "This is how the CastDLC menu looks in-game.",
        changelog_title: "Version History",
        ch1_date: "PATCH 1.3.0",
        ch1_title: "Version 1.3.0 (Patch)",
        ch1_desc: "• Added NPC Switch<br>• WH (ESP), Aimbot and Silent Aim now work on NPCs and bots",
        ch2_date: "UPDATE 1.2.0",
        ch2_title: "Version 1.2.0 (Update)",
        ch2_desc: "• Launcher reworked<br>• Added Silent Aim<br>• Added 3D Box ESP<br>• Wallbang not working yet<br>• Updated to new offsets<br>• Fullbright, Anti-Fling, Anti-AFK<br>• ESP: arrows, radar, skeleton<br>• Configs & autosave",
        install_title: "How to install",
        st1_title: "Download the file",
        st1_desc: "Click the download button to save the script <code>.lua</code> or <code>.exe</code>",
        st2_title: "Open",
        st2_desc: "For Lua: open the executor. For External: run <code>CastDLC-Launcher.exe</code>.",
        st3_title: "Run",
        st3_desc: "Paste the code and press <b>Execute</b> (or run the launcher).",
        footer: "&copy; 2026 CastDLC. All rights reserved.",
        warning: "<b>Warning!</b> Using cheats violates Roblox rules. We are not responsible for possible account bans. Use at your own risk.",
        dl_title: "Choose version",
        dl_lua_desc: "For executors (Xeno, Delta, Solara)",
        dl_lua_btn: "Download .lua",
        dl_ext_desc: "Standalone app (ESP and Fly)",
        dl_ext_btn: "Download .exe",
        dl_real_text: "Recommended executor:",
        back: "← Back to home"
    }
};

let currentLang = 'en';

function applyLanguage(lang) {
    currentLang = lang;
    localStorage.setItem('castdlc_lang', lang);
    document.documentElement.lang = lang;
    document.querySelectorAll('[data-i18n]').forEach(el => {
        const key = el.getAttribute('data-i18n');
        if (translations[lang][key]) el.innerHTML = translations[lang][key];
    });
    const toggleBtn = document.getElementById('lang-toggle');
    if (toggleBtn) toggleBtn.textContent = lang === 'ru' ? 'EN' : 'RU';
}

function toggleLang() {
    applyLanguage(currentLang === 'ru' ? 'en' : 'ru');
}

(function initLang() {
    const saved = localStorage.getItem('castdlc_lang');
    if (saved) { applyLanguage(saved); return; }
    const userLang = (navigator.language || navigator.userLanguage || 'en').toLowerCase();
    applyLanguage(userLang.startsWith('ru') ? 'ru' : 'en');
})();

document.querySelectorAll('a[href^="#"]').forEach(anchor => {
    anchor.addEventListener('click', function (e) {
        e.preventDefault();
        const target = document.querySelector(this.getAttribute('href'));
        if (target) target.scrollIntoView({ behavior: 'smooth' });
    });
});

const revealElements = document.querySelectorAll('.reveal');
const revealObserver = new IntersectionObserver((entries, observer) => {
    entries.forEach(entry => {
        if (entry.isIntersecting) {
            entry.target.classList.add('active');
            observer.unobserve(entry.target);
        }
    });
}, { threshold: 0.15, rootMargin: "0px 0px -50px 0px" });
revealElements.forEach(el => revealObserver.observe(el));

function initParticles(canvasId) {
    const canvas = document.getElementById(canvasId);
    if (!canvas) return;
    const ctx = canvas.getContext('2d');
    let width, height;
    let particles = [];
    const particleCount = 40;

    function resize() {
        width = canvas.width = window.innerWidth;
        height = canvas.height = window.innerHeight;
    }
    window.addEventListener('resize', resize);
    resize();

    class Particle {
        constructor() {
            this.x = Math.random() * width;
            this.y = Math.random() * height;
            this.vx = (Math.random() - 0.5) * 0.5;
            this.vy = (Math.random() - 0.5) * 0.5;
            this.radius = Math.random() * 2 + 0.5;
            this.alpha = Math.random() * 0.5 + 0.1;
        }
        update() {
            this.x += this.vx;
            this.y += this.vy;
            if (this.x < 0 || this.x > width) this.vx *= -1;
            if (this.y < 0 || this.y > height) this.vy *= -1;
        }
        draw() {
            ctx.beginPath();
            ctx.arc(this.x, this.y, this.radius, 0, Math.PI * 2);
            ctx.fillStyle = `rgba(163, 122, 255, ${this.alpha})`;
            ctx.fill();
        }
    }

    for (let i = 0; i < particleCount; i++) particles.push(new Particle());

    function animate() {
        ctx.clearRect(0, 0, width, height);
        particles.forEach(p => { p.update(); p.draw(); });
        requestAnimationFrame(animate);
    }
    animate();
}
if (document.getElementById('particles')) initParticles('particles');
if (document.getElementById('particles-dl')) initParticles('particles-dl');

// Снег
const snowCanvas = document.getElementById('snow');
if (snowCanvas) {
    const ctx = snowCanvas.getContext('2d');
    let width, height, flakes = [];

    function resize() {
        width = snowCanvas.width = window.innerWidth;
        height = snowCanvas.height = window.innerHeight;
    }
    window.addEventListener('resize', resize);
    resize();

    class Snowflake {
        constructor() {
            this.x = Math.random() * width;
            this.y = Math.random() * height;
            this.r = Math.random() * 2 + 0.5;
            this.speed = Math.random() * 1 + 0.5;
            this.drift = (Math.random() - 0.5) * 0.5;
        }
        update() {
            this.y += this.speed;
            this.x += this.drift;
            if (this.y > height) { this.y = -10; this.x = Math.random() * width; }
            if (this.x > width) this.x = 0;
            if (this.x < 0) this.x = width;
        }
        draw() {
            ctx.beginPath();
            ctx.arc(this.x, this.y, this.r, 0, Math.PI * 2);
            ctx.fillStyle = 'rgba(255,255,255,0.7)';
            ctx.fill();
        }
    }

    for (let i = 0; i < 120; i++) flakes.push(new Snowflake());

    (function animate() {
        ctx.clearRect(0, 0, width, height);
        flakes.forEach(f => { f.update(); f.draw(); });
        requestAnimationFrame(animate);
    })();
}

// Скрытие External на мобильных
if (/Android|webOS|iPhone|iPad|iPod|BlackBerry|IEMobile|Opera Mini/i.test(navigator.userAgent)) {
    document.querySelectorAll('.external-card').forEach(el => {
        el.style.display = 'none';
    });
}

// Интерактивная гирлянда
(function initGarland() {
    const bulbs = document.querySelectorAll('.bulb');
    if (!bulbs.length) return;

    let mouseX = -9999, mouseY = -9999, rafId = null;

    document.addEventListener('mousemove', (e) => {
        mouseX = e.clientX;
        mouseY = e.clientY;
        if (!rafId) rafId = requestAnimationFrame(updateGarland);
    });

    document.addEventListener('mouseleave', () => {
        mouseX = -9999;
        mouseY = -9999;
        if (!rafId) rafId = requestAnimationFrame(updateGarland);
    });

    function updateGarland() {
        rafId = null;
        bulbs.forEach((bulb) => {
            const rect = bulb.getBoundingClientRect();
            const bulbX = rect.left + rect.width / 2;
            const bulbY = rect.top + rect.height / 2;
            const dx = mouseX - bulbX;
            const dy = mouseY - bulbY;
            const dist = Math.sqrt(dx * dx + dy * dy);
            const maxDist = 150;
            const maxAngle = 18;
            let angle = 0;
            if (dist < maxDist) {
                const influence = 1 - dist / maxDist;
                angle = Math.sign(dx) * maxAngle * influence;
            }
            bulb.style.transform = `rotate(${angle}deg)`;
        });
        if (mouseX !== -9999 || mouseY !== -9999) {
            rafId = requestAnimationFrame(updateGarland);
        }
    }

    document.addEventListener('mouseout', (e) => {
        if (!e.relatedTarget) {
            bulbs.forEach(b => b.style.transform = 'rotate(0deg)');
        }
    });
})();
