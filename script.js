document.body.classList.add('js-enabled');

// Прокрутка
document.querySelectorAll('a[href^="#"]').forEach(anchor => {
    anchor.addEventListener('click', function (e) {
        e.preventDefault();
        const target = document.querySelector(this.getAttribute('href'));
        if (target) target.scrollIntoView({ behavior: 'smooth' });
    });
});

// Анимации появления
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

// Частицы
function initParticles(canvasId) {
    const canvas = document.getElementById(canvasId);
    if (!canvas) return;
    const ctx = canvas.getContext('2d');
    let width, height;
    let particles = [];
    const particleCount = 50;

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
            this.x += this.vx; this.y += this.vy;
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

// Тема
function toggleTheme() {
    document.body.classList.toggle('light-theme');
    const btn = document.getElementById('theme-toggle');
    if (document.body.classList.contains('light-theme')) {
        btn.innerHTML = "☀️ Тема";
        localStorage.setItem('theme', 'light');
    } else {
        btn.innerHTML = "🌙 Тема";
        localStorage.setItem('theme', 'dark');
    }
}
if (localStorage.getItem('theme') === 'light') {
    document.body.classList.add('light-theme');
    document.addEventListener("DOMContentLoaded", () => {
        const btn = document.getElementById('theme-toggle');
        if(btn) btn.innerHTML = "☀️ Тема";
    });
}
