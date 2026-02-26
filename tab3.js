const Tab3 = {
    data: [
        [0, "Raw Material", "–", "S45C block (130 × 30 × 90 mm)"],
        [1, "① Main pocket (37-110mm)", "Face milling cutter", "Remove large inner volume (Z: 25-65mm)"],
        [2, "② Deep step (110-130mm)", "End mill", "Mill right-side step down to Z=13mm"],
        [3, "③ Through holes (x2)", "Drill bit (Ø10? / Ø20?)", "Drill holes on the left column (X=18.5)"],
        [4, "④ Outer profile / Chamfers", "End mill", "Mill outer contours and corners"],
        [5, "⑤ Surface finish", "Grinding wheel", "Final precision grinding on top faces"]
    ],
    sceneData: null,
    animFrameId: null,
    isAnimatingAll: false,

    init() {
        this.buildTable();
        this.init3D();

        const slider = document.getElementById('ex3-slider');
        const valSpan = document.getElementById('ex3-step-val');
        const descDiv = document.getElementById('ex3-lbl-desc');

        slider.addEventListener('input', (e) => {
            if (this.isAnimatingAll) return;
            const val = parseInt(e.target.value);
            valSpan.textContent = val;
            if (val === 0) descDiv.textContent = "Raw material block (130×30×90 mm)";
            else descDiv.textContent = `Step ${val}: ${this.data[val][3]}`;
            this.drawStep(val);
        });

        document.getElementById('ex3-anim-btn').addEventListener('click', () => this.animateAll());
        document.getElementById('ex3-reset-btn').addEventListener('click', () => {
            this.isAnimatingAll = false;
            slider.value = 0; valSpan.textContent = "0";
            descDiv.textContent = "Raw material block (130×30×90 mm)";
            this.drawStep(0);
        });

        window.addEventListener('resize', () => {
            if (document.getElementById('tab3').classList.contains('active')) {
                this.drawStep(parseInt(slider.value));
            }
        });

        this.drawStep(0);
    },

    buildTable() {
        const tbody = document.querySelector('#ex3-table tbody');
        this.data.forEach((row, i) => {
            if (i === 0) return; // Skip raw material
            const tr = document.createElement('tr');
            row.forEach((cell, idx) => {
                const td = document.createElement('td');
                td.textContent = cell;
                if (idx === 3) td.style.textAlign = 'left';
                tr.appendChild(td);
            });
            tbody.appendChild(tr);
        });
    },

    init3D() {
        this.sceneData = App.createSceneSetup('ex3-canvas-3d');
        if (!this.sceneData) return;
        this.sceneData.camera.position.set(180, 150, 200);
        this.sceneData.controls.target.set(65, 15, 45);
        this.sceneData.controls.update();
    },

    // A helper to create a Box mesh positioned from its corner (like MATLAB)
    addBlock(scene, x, y, z, w, d, h, color, opacity = 1.0) {
        // Three.js BoxGeometry is centered.
        const mesh = App.createBox(w, d, h, color, opacity);
        mesh.position.set(x + w / 2, z + h / 2, y + d / 2); // maps MATLAB Y to Three Z
        scene.add(mesh);
        return mesh;
    },

    addCylinder(scene, x, y, z, r, h, color) {
        const geo = new THREE.CylinderGeometry(r, r, h, 32);
        geo.rotateX(Math.PI / 2); // Align to Z axis equivalent
        const mat = new THREE.MeshPhongMaterial({ color: color, flatShading: false });
        const mesh = new THREE.Mesh(geo, mat);
        mesh.position.set(x, z + h / 2, y);

        const edges = new THREE.EdgesGeometry(geo);
        const line = new THREE.LineSegments(edges, new THREE.LineBasicMaterial({ color: 0x000000, transparent: true, opacity: 0.3 }));
        mesh.add(line);

        scene.add(mesh);
        return mesh;
    },

    drawStep(step, progress = 1.0) {
        if (!this.sceneData) return;
        const { scene, renderer, camera } = this.sceneData;

        // Clean up text sprites and meshes
        scene.children = scene.children.filter(c => c.type === 'AmbientLight' || c.type === 'DirectionalLight' || c.type === 'GridHelper');

        const colDef = 0x8cbdfc;  // Solid material
        const colRem = 0xffe6e6;  // Red tint (removed)
        const colNew = 0xe6ffe6;  // Green tint (newly removed in this step)

        const getAlpha = (s, target) => {
            if (s < target) return 1.0;
            if (s === target) return 1.0 - 0.7 * progress;
            return 0.0;
        };
        const getColor = (s, target) => {
            if (s < target) return colDef;
            if (s === target) return colNew;
            return colRem;
        };

        // Base geometry map based on the MATLAB coordinates
        // Left Column (Always solid)
        if (getAlpha(step, 99) > 0) this.addBlock(scene, 0, 0, 0, 37, 30, 90, colDef, 1.0);

        // Bottom Bar
        if (getAlpha(step, 99) > 0) this.addBlock(scene, 37, 0, 0, 73, 30, 25, colDef, 1.0);

        // Top Bar
        if (getAlpha(step, 99) > 0) this.addBlock(scene, 37, 0, 65, 53, 30, 25, colDef, 1.0);

        // Right Upper Block
        if (getAlpha(step, 99) > 0) this.addBlock(scene, 90, 0, 65, 40, 30, 25, colDef, 1.0);

        // Right Lower Bar
        if (getAlpha(step, 99) > 0) this.addBlock(scene, 110, 0, 0, 20, 30, 25, colDef, 1.0);

        // POCKET #1 (Removed in Step 1)
        let a = getAlpha(step, 1);
        if (a > 0) this.addBlock(scene, 37, 0, 25, 73, 30, 40, getColor(step, 1), a);

        // STEP #2 (Removed in Step 2)
        a = getAlpha(step, 2);
        if (a > 0) this.addBlock(scene, 110, 0, 25, 20, 30, 40, getColor(step, 2), a);

        // HOLES #3
        a = getAlpha(step, 3);
        if (a > 0) {
            // Draw dummy filler cylinders if a > 0.
            // When material is removed (a approaches 0), they fade out, mimicking drilled holes
            this.addCylinder(scene, 18.5, 15, 20, 5, 30, getColor(step, 3)).material.opacity = a;
            this.addCylinder(scene, 18.5, 15, 70, 5, 30, getColor(step, 3)).material.opacity = a;
        }

        // CHAMFERS/OUTER #4 (Simplified as corner blocks)
        a = getAlpha(step, 4);
        if (a > 0) {
            this.addBlock(scene, 0, 0, 80, 10, 30, 10, getColor(step, 4), a);
            this.addBlock(scene, 120, 0, 80, 10, 30, 10, getColor(step, 4), a);
        }

        // GRINDING #5 
        a = getAlpha(step, 5);
        if (a > 0) {
            this.addBlock(scene, 0, 0, 88, 130, 30, 2, getColor(step, 5), a);
        }

        // Tools rendering during animation based on progress
        if (progress > 0 && progress < 1) {
            const toolGrp = new THREE.Group(); scene.add(toolGrp);
            const pr = progress;
            if (step === 1) { // Face Mill
                const m = this.addCylinder(toolGrp, 73, 15, 65 + 10 * Math.sin(pr * Math.PI), 20, 5, 0xe74c3c);
                m.rotation.x = pr * 20;
            } else if (step === 2) { // End mill
                const m = this.addCylinder(toolGrp, 120, 15, 65 - 40 * pr, 5, 30, 0x95a5a6);
                m.rotation.y = pr * 30;
            } else if (step === 3) { // Drill
                const m = this.addCylinder(toolGrp, 18.5, 15, 70 + 20 - 40 * pr, 5, 30, 0x34495e);
                m.rotation.y = pr * 40;
            } else if (step === 5) { // Grinding
                const m = this.addCylinder(toolGrp, 130 * pr, 15, 95, 15, 4, 0x27ae60);
                m.rotation.z = Math.PI / 2; m.rotation.x = pr * 50;
            }
        }

        renderer.render(scene, camera);
    },

    async animateAll() {
        if (!this.sceneData || this.isAnimatingAll) return;
        this.isAnimatingAll = true;

        const slider = document.getElementById('ex3-slider');
        const valSpan = document.getElementById('ex3-step-val');
        const descDiv = document.getElementById('ex3-lbl-desc');
        const btn = document.getElementById('ex3-anim-btn');
        const { camera } = this.sceneData;

        btn.disabled = true; btn.textContent = "⏳ Animating...";

        // Ensure we start from Step 1 if currently at 0, otherwise start from current
        let startStep = parseInt(slider.value);
        if (startStep === 0) startStep = 1;
        if (startStep > 5) { // Reset to 1 if already finished
            startStep = 1;
            this.drawStep(0);
        }

        const framesPerStep = 40;
        const frameTime = 30;

        for (let s = startStep; s <= 5; s++) {
            if (!this.isAnimatingAll) break; // Interrupted

            slider.value = s; valSpan.textContent = s;
            descDiv.textContent = `Step ${s}: ${this.data[s][3]}`;

            for (let f = 1; f <= framesPerStep; f++) {
                if (!this.isAnimatingAll) break;
                let prog = f / framesPerStep;

                const ang = (200 - s * 10 - 10 * prog) * (Math.PI / 180);
                camera.position.x = 220 * Math.cos(ang) + 65;
                camera.position.z = 220 * Math.sin(ang);
                camera.lookAt(65, 15, 45);

                this.drawStep(s, prog);
                await new Promise(r => setTimeout(r, frameTime));
            }
            if (!this.isAnimatingAll) break;

            // Finalize step
            this.drawStep(s, 1.0);
            await new Promise(r => setTimeout(r, 400)); // Pause between steps
        }

        btn.disabled = false; btn.textContent = "▶ Animate All";
        this.isAnimatingAll = false;
    }
};
