// Global State & Initialization
const App = {
    tabs: document.querySelectorAll('.tab-btn'),
    contents: document.querySelectorAll('.tab-content'),

    init() {
        this.setupTabs();

        // Initialize Tab Logic (Defined in respective tabX.js files)
        if (typeof Tab1 !== 'undefined') Tab1.init();
        if (typeof Tab2 !== 'undefined') Tab2.init();
        if (typeof Tab3 !== 'undefined') Tab3.init();

        // Ensure proper rendering of the initially active tab
        setTimeout(() => this.triggerResize(), 100);
    },

    setupTabs() {
        this.tabs.forEach(tab => {
            tab.addEventListener('click', () => {
                // Remove active class from all
                this.tabs.forEach(t => t.classList.remove('active'));
                this.contents.forEach(c => c.classList.remove('active'));

                // Add active class to clicked tab
                tab.classList.add('active');
                const targetId = tab.getAttribute('data-target');
                document.getElementById(targetId).classList.add('active');

                // Trigger window resize to force WebGL/Canvas to recalculate dimensions
                this.triggerResize();
            });
        });
    },

    triggerResize() {
        window.dispatchEvent(new Event('resize'));
    },

    // 3D Helper: Creates a standard Three.js Scene setup
    createSceneSetup(containerId) {
        const container = document.getElementById(containerId);
        if (!container) return null;

        const scene = new THREE.Scene();
        scene.background = new THREE.Color(0xfafbfc);

        // Grid & Axes
        const gridHelper = new THREE.GridHelper(20, 20, 0xdddddd, 0xeeeeee);
        scene.add(gridHelper);

        const camera = new THREE.PerspectiveCamera(45, container.clientWidth / container.clientHeight, 0.1, 1000);
        camera.position.set(10, 8, 10);
        camera.lookAt(0, 0, 0);

        const renderer = new THREE.WebGLRenderer({ antialias: true, alpha: true });
        renderer.setSize(container.clientWidth, container.clientHeight);
        renderer.setPixelRatio(window.devicePixelRatio);
        container.appendChild(renderer.domElement);

        const controls = new THREE.OrbitControls(camera, renderer.domElement);
        controls.enableDamping = true;
        controls.dampingFactor = 0.05;

        // Lights
        const ambientLight = new THREE.AmbientLight(0xffffff, 0.6);
        scene.add(ambientLight);

        const dirLight = new THREE.DirectionalLight(0xffffff, 0.8);
        dirLight.position.set(10, 20, 10);
        scene.add(dirLight);

        // Handle Resize
        window.addEventListener('resize', () => {
            if (container.clientWidth === 0) return; // Tab is hidden
            camera.aspect = container.clientWidth / container.clientHeight;
            camera.updateProjectionMatrix();
            renderer.setSize(container.clientWidth, container.clientHeight);
        });

        return { scene, camera, renderer, controls, container };
    },

    // 3D Helper: Draw Box
    createBox(w, h, d, color, opacity = 1.0) {
        const geo = new THREE.BoxGeometry(w, h, d);
        const mat = new THREE.MeshPhongMaterial({
            color: color,
            transparent: opacity < 1.0,
            opacity: opacity,
            flatShading: false,
            shininess: 30
        });
        const mesh = new THREE.Mesh(geo, mat);

        // Add distinct edges
        const edges = new THREE.EdgesGeometry(geo);
        const line = new THREE.LineSegments(edges, new THREE.LineBasicMaterial({ color: 0x000000, transparent: true, opacity: 0.3 }));
        mesh.add(line);

        return mesh;
    }
};

window.addEventListener('DOMContentLoaded', () => App.init());
