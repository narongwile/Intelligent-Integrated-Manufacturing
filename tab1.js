const Tab1 = {
    data: [
        ['Lathe', 'W', '-', 'T', '-', 'T'],
        ['Drilling machine', 'T', '-', '-', '-', 'T'],
        ['Boring machine', 'T', '-', 'W,T', 'T', 'T'],
        ['Milling machine', 'T', '-', 'W,T', 'W,T', 'W,T'],
        ['Planer', '-', 'W', '-', 'T', 'T'],
        ['Shaper', '-', 'T', '-', 'W', 'T,W'],
        ['Vertical shaper', '-', 'T', 'W', 'W', '-'],
        ['Broaching machine', '-', 'T', '-', '(T)', '-'],
        ['Surface grinder', 'T', '-', 'W', '-', 'W'],
        ['Cylindrical grinder', 'T', '-', 'W', 'T,W', '-'],
        ['Machining center', 'T', '-', 'W,T', 'W,T', 'W,T'],
        ['Honing machine', 'T', 'T', '-', '-', 'W']
    ],
    activeMachine: null,
    sceneData: null,
    animFrameId: null,

    init() {
        this.buildTable();
        this.buildDropdown();
        this.init3D();

        // Initial render
        this.selectMachine(this.data[0][0]);

        document.getElementById('ex1-anim-btn').addEventListener('click', () => {
            this.animate3D();
        });

        // Ensure canvas draws when tab is shown
        window.addEventListener('resize', () => {
            if (document.getElementById('tab1').classList.contains('active')) {
                this.draw2D();
            }
        });
    },

    buildTable() {
        const tbody = document.querySelector('#ex1-table tbody');
        this.data.forEach(row => {
            const tr = document.createElement('tr');
            row.forEach((cell, idx) => {
                const td = document.createElement('td');
                td.textContent = cell;
                if (idx === 0) td.style.textAlign = 'left';
                tr.appendChild(td);
            });
            tbody.appendChild(tr);
        });
    },

    buildDropdown() {
        const select = document.getElementById('ex1-select');
        this.data.forEach(row => {
            const opt = document.createElement('option');
            opt.value = opt.textContent = row[0];
            select.appendChild(opt);
        });
        select.addEventListener('change', (e) => this.selectMachine(e.target.value));
    },

    selectMachine(name) {
        this.activeMachine = this.data.find(r => r[0] === name);
        this.draw2D();
        this.reset3D();
    },

    // --------------- 2D Schematic --------------- //
    draw2D() {
        const container = document.getElementById('ex1-canvas-2d');
        if (container.clientWidth === 0) return;

        const cvs = document.createElement('canvas');
        cvs.width = container.clientWidth;
        cvs.height = container.clientHeight;
        container.innerHTML = '';
        container.appendChild(cvs);

        const ctx = cvs.getContext('2d');
        const scale = Math.min(cvs.width / 1000, cvs.height / 800);
        ctx.scale(scale, scale);
        // Center drawing slightly
        ctx.translate(100, 300);

        const row = this.activeMachine;
        if (!row) return;

        ctx.font = '24px sans-serif';
        ctx.fillText(row[0] + ' — Schematic', 0, -200);

        // Workpiece
        ctx.fillStyle = '#b3d9ff'; ctx.strokeStyle = '#000'; ctx.lineWidth = 3;
        ctx.fillRect(0, 0, 500, 250);
        ctx.strokeRect(0, 0, 500, 250);
        ctx.fillStyle = '#000'; ctx.font = 'bold 20px sans-serif';
        ctx.fillText('Workpiece', 200, 135);

        // Tool
        ctx.fillStyle = '#e68080';
        ctx.fillRect(200, -200, 150, 150);
        ctx.strokeRect(200, -200, 150, 150);
        ctx.fillStyle = '#fff';
        ctx.fillText('Tool', 255, -115);

        // Helper to draw arrow
        const drawArrow = (x, y, dx, dy, color, label, ldx, ldy) => {
            ctx.strokeStyle = ctx.fillStyle = color;
            ctx.beginPath(); ctx.moveTo(x, y); ctx.lineTo(x + dx, y + dy); ctx.stroke();
            // Arrowhead
            ctx.beginPath();
            const angle = Math.atan2(dy, dx);
            ctx.moveTo(x + dx, y + dy);
            ctx.lineTo(x + dx - 20 * Math.cos(angle - Math.PI / 6), y + dy - 20 * Math.sin(angle - Math.PI / 6));
            ctx.lineTo(x + dx - 20 * Math.cos(angle + Math.PI / 6), y + dy - 20 * Math.sin(angle + Math.PI / 6));
            ctx.fill();
            ctx.fillText(label, x + dx + ldx, y + dy + ldy);
        };

        // Cutting
        ctx.lineWidth = 4;
        const oColor = '#ff8000';
        if (row[1] === 'W') { // Rotary Workpiece
            ctx.beginPath(); ctx.strokeStyle = oColor;
            ctx.arc(250, 125, 180, 0, 1.5 * Math.PI); ctx.stroke();
            ctx.fillStyle = oColor; ctx.fillText('Rotary (W)', -100, -30);
        } else if (row[1] === 'T') {
            ctx.beginPath(); ctx.strokeStyle = oColor;
            ctx.arc(275, -125, 80, 0, 1.5 * Math.PI); ctx.stroke();
            ctx.fillStyle = oColor; ctx.fillText('Rotary (T)', 50, -250);
        }

        if (row[2] === 'W') { drawArrow(0, 125, -150, 0, oColor, 'Linear (W)', 10, -10); }
        else if (row[2] === 'T') { drawArrow(275, -200, -150, 0, oColor, 'Linear (T)', 10, -10); }

        // Feeds
        const feeds = [row[3], row[4], row[5]];
        const feedLabels = ['x', 'y', 'z'];
        const feedColors = ['#339933', '#3366cc', '#993399'];
        const ypos = [100, 160, 220];

        feeds.forEach((val, k) => {
            if (val !== '-') {
                drawArrow(550, ypos[k], 120, 0, feedColors[k], `Feed ${feedLabels[k]} (${val})`, 10, 5);
            }
        });
    },

    // --------------- 3D Logic --------------- //
    init3D() {
        this.sceneData = App.createSceneSetup('ex1-canvas-3d');
        if (!this.sceneData) return;
        this.sceneData.camera.position.set(8, 6, 8);
    },

    reset3D() {
        if (!this.sceneData) return;
        if (this.animFrameId) cancelAnimationFrame(this.animFrameId);

        const { scene, renderer, camera } = this.sceneData;
        const row = this.activeMachine;

        // Clear meshes
        scene.children = scene.children.filter(c => c.type === 'AmbientLight' || c.type === 'DirectionalLight' || c.type === 'GridHelper');

        // Draw static base
        const wp = App.createBox(4, 1.5, 2, 0x8cbdfc, 0.7);
        wp.position.set(0, 0.75, 0);
        scene.add(wp);

        const tool = App.createBox(1.2, 1, 1.4, 0xe66666, 0.8);
        tool.position.set(1.5, 2, 0.3);
        scene.add(tool);

        // Arrows are skipped for static in web, relying on "Animate" button.
        renderer.render(scene, camera);

        document.getElementById('ex1-anim-btn').disabled = false;
        document.getElementById('ex1-anim-btn').textContent = "▶ Animate 3D";
    },

    animate3D() {
        if (!this.sceneData || !this.activeMachine) return;
        const btn = document.getElementById('ex1-anim-btn');
        btn.disabled = true;
        btn.textContent = "⏳ Running...";

        const { scene, renderer, camera } = this.sceneData;
        const row = this.activeMachine;

        let startTime = performance.now();
        const duration = 3000; // 3 seconds

        scene.children = scene.children.filter(c => c.type === 'AmbientLight' || c.type === 'DirectionalLight' || c.type === 'GridHelper');

        // Geometries
        const wpGrp = new THREE.Group(); scene.add(wpGrp);
        const toolGrp = new THREE.Group(); scene.add(toolGrp);

        if (row[1] === 'W') { // Cylinder for lathe
            const cyl = new THREE.Mesh(new THREE.CylinderGeometry(1.2, 1.2, 4, 32), new THREE.MeshPhongMaterial({ color: 0x8cbdfc, transparent: true, opacity: 0.8 }));
            cyl.rotation.z = Math.PI / 2; cyl.position.set(0, 1.2, 0); wpGrp.add(cyl);
        } else {
            const wp = App.createBox(4, 1.5, 2, 0x8cbdfc, 0.7); wp.position.set(0, 0.75, 0); wpGrp.add(wp);
        }

        if (row[1] === 'T') { // Tool rotates
            const cyl = new THREE.Mesh(new THREE.CylinderGeometry(0.4, 0.4, 3, 16), new THREE.MeshPhongMaterial({ color: 0xe66666, transparent: true, opacity: 0.8 }));
            cyl.position.set(1.5, 2, 0); toolGrp.add(cyl);
        } else if (row[2] === 'T') { // Shaper linear
            const tool = App.createBox(1.2, 1, 1.4, 0xe66666, 0.8); tool.position.set(1.5, 2, 0); toolGrp.add(tool);
            const ram = App.createBox(2.2, 0.4, 1, 0x999999, 0.8); ram.position.set(0.5, 2.5, 0); toolGrp.add(ram);
        } else {
            const tool = App.createBox(1.2, 1, 1.4, 0xe66666, 0.8); tool.position.set(1.5, 2, 0); toolGrp.add(tool);
        }

        const animate = (time) => {
            let elapsed = time - startTime;
            let t = Math.min(elapsed / duration, 1.0);

            // Camera Orbit
            const angle = (135 + 60 * t) * (Math.PI / 180);
            camera.position.x = 10 * Math.cos(angle);
            camera.position.z = 10 * Math.sin(angle);
            camera.lookAt(0, 0, 0);

            // Motions
            const rotAngle = t * 4 * Math.PI;
            const osc = Math.sin(t * 4 * Math.PI);

            wpGrp.position.set(0, 0, 0); wpGrp.rotation.set(0, 0, 0);
            toolGrp.position.set(0, 0, 0); toolGrp.rotation.set(0, 0, 0);

            if (row[1] === 'W') wpGrp.rotation.x = rotAngle;
            if (row[2] === 'W') wpGrp.position.x = osc * 1.5;

            if (row[1] === 'T') toolGrp.rotation.y = rotAngle;
            if (row[2] === 'T') toolGrp.position.x = osc * 1.5;

            renderer.render(scene, camera);

            if (t < 1.0) {
                this.animFrameId = requestAnimationFrame(animate);
            } else {
                btn.disabled = false;
                btn.textContent = "▶ Animate 3D";
                this.reset3D();
            }
        };
        this.animFrameId = requestAnimationFrame(animate);
    }
};
