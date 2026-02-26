const Tab2 = {
    chartInstance: null,
    sceneData: null,
    animFrameId: null,

    init() {
        this.init3D();

        const inputs = ['ex2-f', 'ex2-n', 'ex2-r', 'ex2-t'];
        inputs.forEach(id => {
            document.getElementById(id).addEventListener('change', () => this.calculate());
        });

        document.getElementById('ex2-calc-btn').addEventListener('click', () => this.calculate());
        document.getElementById('ex2-anim-btn').addEventListener('click', () => this.animate3D());

        window.addEventListener('resize', () => {
            if (document.getElementById('tab2').classList.contains('active')) {
                this.calculate();
            }
        });
    },

    getValues() {
        return {
            f: parseFloat(document.getElementById('ex2-f').value),
            n: parseFloat(document.getElementById('ex2-n').value),
            r: parseFloat(document.getElementById('ex2-r').value),
            t: parseFloat(document.getElementById('ex2-t').value)
        };
    },

    calculate() {
        const { f, n, r, t } = this.getValues();
        if (!f || !n || !r || !t) return;

        const fz = f / (n * t);
        const H = Math.pow(f, 2) / (8 * r * Math.pow(n, 2) * Math.pow(t, 2));

        document.getElementById('ex2-lbl-fz').textContent = `f_z = f/(n·t) = ${fz.toFixed(4)} mm/tooth`;
        document.getElementById('ex2-lbl-h').textContent = `H = f²/(8rn²t²) = ${H.toFixed(6)} mm = ${(H * 1000).toFixed(3)} µm`;

        this.draw2D(fz, H, r);
        this.updateChart(f, n, r, t, H);
        this.updateStatic3D(fz, H, r);
    },

    draw2D(fz, H, r) {
        const container = document.getElementById('ex2-canvas-2d');
        const cvs = document.getElementById('ex2-canvas-ctx-2d');
        if (container.clientWidth === 0) return;

        cvs.width = container.clientWidth;
        cvs.height = container.clientHeight;
        const ctx = cvs.getContext('2d');
        ctx.clearRect(0, 0, cvs.width, cvs.height);

        const padding = 50;
        const drawWidth = cvs.width - 2 * padding;
        const drawHeight = cvs.height - 2 * padding;

        const nCusps = 8;
        const totalX = nCusps * fz;
        const scaleX = drawWidth / totalX;

        // Exaggerate Y scale heavily because H is very small (e.g. 0.002 mm)
        const scaleY = drawHeight / (H * 4);

        ctx.translate(padding, cvs.height - padding);

        // Draw Cusp Profile
        ctx.beginPath();
        ctx.moveTo(0, 0);
        ctx.lineTo(drawWidth, 0);
        ctx.strokeStyle = '#000'; ctx.lineWidth = 2; ctx.stroke();

        ctx.beginPath();
        ctx.fillStyle = 'rgba(112, 161, 255, 0.5)';
        ctx.strokeStyle = '#003365';
        ctx.lineWidth = 3;

        for (let i = 0; i < nCusps; i++) {
            const cx = (i * fz) * scaleX;
            for (let th = 0; th <= Math.PI; th += 0.05) {
                const xArc = cx + (r * scaleX) * Math.cos(th);
                const rawYArc = r * Math.sin(th) - r + H;
                const yArc = Math.max(rawYArc, 0) * scaleY;
                if (xArc >= 0 && xArc <= drawWidth) {
                    if (th === 0 && i === 0) ctx.moveTo(xArc, -yArc);
                    else ctx.lineTo(xArc, -yArc);
                }
            }
        }
        ctx.lineTo(drawWidth, 0);
        ctx.lineTo(0, 0);
        ctx.fill(); ctx.stroke();

        // Annotate H
        const midX = (nCusps / 2 - 0.5) * fz * scaleX;
        ctx.beginPath();
        ctx.moveTo(midX, 0); ctx.lineTo(midX, -H * scaleY);
        ctx.strokeStyle = 'red'; ctx.stroke();
        ctx.fillStyle = 'red'; ctx.font = 'bold 16px sans-serif';
        ctx.fillText(`H = ${H.toFixed(4)} mm`, midX + 10, -H * scaleY / 2);

        // Annotate fz
        ctx.beginPath();
        ctx.moveTo(0, 20); ctx.lineTo(fz * scaleX, 20);
        ctx.strokeStyle = 'purple'; ctx.stroke();
        ctx.fillStyle = 'purple';
        ctx.fillText(`f_z = ${fz.toFixed(4)}`, (fz * scaleX) / 2 - 30, 40);
    },

    updateChart(f, n, r, t, Hbase) {
        const cvs = document.getElementById('ex2-chart');

        const H_vals = [
            Math.pow(2 * f, 2) / (8 * r * Math.pow(n, 2) * Math.pow(t, 2)),
            Math.pow(f, 2) / (8 * r * Math.pow(2 * n, 2) * Math.pow(t, 2)),
            Math.pow(f, 2) / (8 * r * Math.pow(n, 2) * Math.pow(2 * t, 2)),
            Math.pow(f, 2) / (8 * (2 * r) * Math.pow(n, 2) * Math.pow(t, 2))
        ];
        const ratios = H_vals.map(h => h / Hbase);

        if (this.chartInstance) {
            this.chartInstance.data.datasets[0].data = ratios;
            this.chartInstance.update();
            return;
        }

        this.chartInstance = new Chart(cvs, {
            type: 'bar',
            data: {
                labels: ['f ×2', 'n ×2', 't ×2', 'r ×2'],
                datasets: [{
                    label: 'H ratio vs baseline',
                    data: ratios,
                    backgroundColor: ['#e74c3c', '#2ecc71', '#3498db', '#f39c12']
                }]
            },
            options: {
                responsive: true,
                maintainAspectRatio: false,
                plugins: {
                    title: { display: true, text: 'Effect of Doubling Each Parameter on H' }
                },
                scales: {
                    y: { beginAtZero: true, max: 5 }
                }
            }
        });
    },

    init3D() {
        this.sceneData = App.createSceneSetup('ex2-canvas-3d');
        if (!this.sceneData) return;
        this.sceneData.camera.position.set(15, 10, 15);
    },

    updateStatic3D(fz, H, r) {
        if (!this.sceneData) return;
        const { scene, renderer, camera } = this.sceneData;

        // Remove old objects
        scene.children = scene.children.filter(c => c.type === 'AmbientLight' || c.type === 'DirectionalLight' || c.type === 'GridHelper');

        // Draw flat block for static view (animation builds the cusps)
        const wp = App.createBox(10, 2, 8, 0x8cbdfc, 0.9);
        wp.position.set(5, 1, 4);
        scene.add(wp);

        document.getElementById('ex2-anim-btn').disabled = false;
        document.getElementById('ex2-anim-btn').textContent = "▶ Animate Milling";

        renderer.render(scene, camera);
    },

    animate3D() {
        if (!this.sceneData) return;
        const { f, n, r, t } = this.getValues();
        const fz = f / (n * t); const H = Math.pow(f, 2) / (8 * r * n * n * t * t);

        const btn = document.getElementById('ex2-anim-btn');
        btn.disabled = true; btn.textContent = "⏳ Milling...";

        const { scene, renderer, camera } = this.sceneData;
        scene.children = scene.children.filter(c => c.type === 'AmbientLight' || c.type === 'DirectionalLight' || c.type === 'GridHelper');

        const xLen = 10; const zLen = 8;
        const hVis = Math.max(H * 50, 0.1); // Exaggerate H visually for 3D

        const wpBase = App.createBox(xLen, 2, zLen, 0x8cbdfc, 0.85);
        wpBase.position.set(xLen / 2, 1 - hVis, zLen / 2);
        scene.add(wpBase);

        const cutterGrp = new THREE.Group(); scene.add(cutterGrp);
        const cutterMat = new THREE.MeshPhongMaterial({ color: 0xe74c3c, transparent: true, opacity: 0.8 });
        const cutterBody = new THREE.Mesh(new THREE.CylinderGeometry(1.5, 1.5, 0.5, 32), cutterMat);
        cutterBody.position.set(0, 2, 0); cutterGrp.add(cutterBody);

        const spindle = new THREE.Mesh(new THREE.CylinderGeometry(0.3, 0.3, 3, 16), new THREE.MeshPhongMaterial({ color: 0x95a5a6 }));
        spindle.position.set(0, 3.5, 0); cutterGrp.add(spindle);

        // Inserts (black boxes attached to cutter)
        for (let i = 0; i < t; i++) {
            const angle = i * (2 * Math.PI / t);
            const ins = new THREE.Mesh(new THREE.BoxGeometry(0.4, 0.6, 0.4), new THREE.MeshPhongMaterial({ color: 0x222222 }));
            ins.position.set(1.4 * Math.cos(angle), 1.7, 1.4 * Math.sin(angle));
            cutterGrp.add(ins);
        }

        const duration = 4000;
        let startTime = performance.now();

        const animate = (time) => {
            let elapsed = time - startTime;
            let ratio = Math.min(elapsed / duration, 1.0);

            // Orbit camera
            const camAng = (135 + 30 * ratio) * (Math.PI / 180);
            camera.position.x = 15 * Math.cos(camAng);
            camera.position.z = 15 * Math.sin(camAng);
            camera.lookAt(xLen / 2, 0, zLen / 2);

            // Move cutter
            const cX = -2 + (xLen + 4) * ratio;
            cutterGrp.position.set(cX, 0, zLen / 2);
            cutterGrp.rotation.y = ratio * 20 * Math.PI; // Spin fast

            // Add cusp boxes behind cutter
            if (cX > 0 && Math.floor(cX / fz) > scene.children.length - 4) {
                const cuspBar = App.createBox(Math.min(fz, 0.5), hVis, zLen, 0x3498db, 0.9);
                cuspBar.position.set(cX - 1.5, 2 - hVis / 2, zLen / 2);
                scene.add(cuspBar);
            }

            renderer.render(scene, camera);

            if (ratio < 1.0) {
                this.animFrameId = requestAnimationFrame(animate);
            } else {
                btn.disabled = false; btn.textContent = "▶ Animate Milling";
            }
        };
        this.animFrameId = requestAnimationFrame(animate);
    }
};
