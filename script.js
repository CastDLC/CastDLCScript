// --- НОВОГОДНИЙ СНЕГ ---
function initSnow() {
    const canvas = document.getElementById('snow');
    if (!canvas) return;
    const ctx = canvas.getContext('2d');
    let width, height, flakes = [];

    function resize() {
        width = canvas.width = window.innerWidth;
        height = canvas.height = window.innerHeight;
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

    function animate() {
        ctx.clearRect(0, 0, width, height);
        flakes.forEach(f => { f.update(); f.draw(); });
        requestAnimationFrame(animate);
    }
    animate();
}
initSnow();
