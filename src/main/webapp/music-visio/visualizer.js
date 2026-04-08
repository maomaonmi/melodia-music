// ===== 全局变量 =====
const canvas = document.getElementById('canvas');
const audioFile = document.getElementById('audioFile');
const playBtn = document.getElementById('playBtn');
const pauseBtn = document.getElementById('pauseBtn');
const cameraBtn = document.getElementById('cameraBtn');

let audioContext;
let analyser;
let audio;
let dataArray;
let scene, camera, renderer;
let composer = null;
let composerScreen = null;
let tempRenderTarget, accumRenderTargets = [], accumWrite = 0;
let particles = [];
let spectrumBars = [];
let macheCircles = [];
let time = 0;
let isAudioInitialized = false;
let coreMesh;
let corePosition = 0;
let isSharedAudioMode = false;
let sharedAudioAnalyser = null;

// ===== 新增：彗星尾迹粒子系统 =====
let cometParticles = [];
let trailParticles = [];
let vortexParticles = [];
let evolutionPhase = 0; // 0: 单粒子, 1: 进化中, 2: 漩涡完成

// ===== 轨迹历史记录 =====
let cometTrailHistory = []; // 存储彗星历史位置
const MAX_TRAIL_HISTORY = 2000; // 最多记录2000个历史位置

// ===== 轨迹线系统 =====
let trailLineMesh = null; // 轨迹线网格

// ===== 脉冲环系统 =====
let pulseRings = []; // 脉冲环数组，每个环爆发后留在原地

// ===== 3D 音符粒子系统（独立层级）=====
let musicNoteLayer = null; // 音符专用场景层
let musicNoteCamera = null; // 音符专用相机
let musicNoteRenderer = null; // 音符专用渲染器
let musicNoteFont = null; // 加载的字体
let musicNoteParticles = []; // 音符粒子数组
const MUSIC_NOTES = ['♪', '♫', '♬', '♩', '🎵', '🎶']; // 音乐符号

// ===== 星球系统 =====
let planets = []; // 星球数组
const PLANET_COLORS = [0xff6b6b, 0x4ecdc4, 0xffe66d, 0x95e1d3, 0xf38181, 0xaa96da, 0xfcbad3]; // 星球颜色

// ===== 星空背景系统 =====
let starField = null; // 星空粒子系统
let starFieldLayers = []; // 多层星空（远近不同）

// ===== 全局配置参数（可实时调节）=====
const config = {
  particleCount: 3000,      // 星空粒子数量
  subParticleCount: 1500,   // 子粒子数量
  maxSpeed: 5.0,            // 最大速度
  initSpeed: 2.0,           // 初始速度
  themeColor: '#00d4ff',    // 主题颜色
  triggerThreshold: 128,    // 音频触发阈值
  exposure: 1.0,            // 曝光
  contrast: 1.0,            // 对比度
  cometSpeed: 2.0,          // 彗星速度
  pulseRingSize: 1.0,       // 脉冲环大小倍数
  trailLength: 2000,        // 尾迹长度
  planetCount: 15,          // 星球数量
  // 脉冲环高级设置
  ringDensity: 50,         // 脉冲环密度 (10-100)
  ringIntensity: 1.0,      // 脉冲环强度 (0.1-3)
  ringCompactness: 1.0,    // 脉冲环紧凑度 (0.1-3)
  musicContrast: 1.0,       // 音乐对比度 (0.1-5)
  // 背景图片设置
  bgOpacity: 0.5,          // 背景透明度
  // WASD控制设置
  controlSensitivity: 1.0, // WASD控制灵敏度 (0.1-5)
  boostMultiplier: 2.0,     // 加速倍数 (1.5-5)
  acceleration: 0.05,      // 加速度（值越大转向越快）
  friction: 0.92           // 摩擦力（值越小停下越快）
};

// ===== 背景图片变量 =====
// 背景图片纹理
let bgImageTexture = null;
// 背景颜色（用于恢复）
let originalBgColor = 0x000814;
// 保存原始皮肤设置（用于恢复）
let currentSkinId = '1';

// ===== 鼠标控制变量 =====
let mouseX = 0;
let mouseY = 0;
let isMouseDown = false;
let cameraAngleX = 0; // 水平角度
let cameraAngleY = 0; // 垂直角度
let cameraRadius = 150; // 相机距离
let isCameraControlEnabled = false; // 相机控制是否启用

// ===== WASD键盘控制变量 =====
const keys = {
  w: false,
  a: false,
  s: false,
  d: false,
  shift: false
};
let userVelocity = new THREE.Vector3(0, 0, 0); // 用户控制的速度向量
let isUserControlling = false; // 是否正在使用WASD控制
let isWASDControlEnabled = false; // WASD控制是否启用（通过按钮切换）

// ===== Three.js 场景初始化 =====
function initScene() {
  scene = new THREE.Scene();
  scene.background = new THREE.Color(0x000814);
  scene.fog = new THREE.Fog(0x000814, 800, 1500);

  camera = new THREE.PerspectiveCamera(75, window.innerWidth / window.innerHeight, 0.1, 10000);
  // 设置初始相机位置（使用球坐标）
  camera.position.set(0, 0, cameraRadius);
  camera.lookAt(0, 0, 0);

  try {
    renderer = new THREE.WebGLRenderer({ 
      canvas, 
      antialias: true, 
      alpha: true,
      powerPreference: "high-performance",
      failIfMajorPerformanceCaveat: false
    });
    renderer.setSize(window.innerWidth, window.innerHeight);
    renderer.setPixelRatio(Math.min(window.devicePixelRatio, 2)); // 限制像素比
    renderer.shadowMap.enabled = true;
  } catch (e) {
    console.error('WebGL 初始化失败:', e);
    alert('您的浏览器不支持 WebGL，无法运行此可视化效果。请尝试使用 Chrome 或 Firefox 浏览器。');
    return;
  }

  composer = null;

  const ambientLight = new THREE.AmbientLight(0xffffff, 0.4);
  scene.add(ambientLight);

  const pointLight = new THREE.PointLight(0x00d4ff, 1.5, 500);
  pointLight.position.set(200, 200, 200);
  pointLight.castShadow = true;
  scene.add(pointLight);

  // 移除中心球体，以彗星为中心
  coreMesh = null;

  createParticles(600);
  // 移除彩色频谱条
  // createSpectrumBars(64);
  // 创建从彗星向外扩散的脉冲环
  createPulseRings(15);

  // ===== 创建彗星粒子系统 =====
  createCometSystem();

  // ===== 创建漩涡粒子系统 =====
  createVortexSystem();

  window.addEventListener('resize', onWindowResize);

  // ===== WASD键盘事件监听 =====
  window.addEventListener('keydown', (e) => {
    const key = e.key.toLowerCase();
    if (key === 'w') keys.w = true;
    if (key === 'a') keys.a = true;
    if (key === 's') keys.s = true;
    if (key === 'd') keys.d = true;
    if (key === 'shift') keys.shift = true;
  });

  window.addEventListener('keyup', (e) => {
    const key = e.key.toLowerCase();
    if (key === 'w') keys.w = false;
    if (key === 'a') keys.a = false;
    if (key === 's') keys.s = false;
    if (key === 'd') keys.d = false;
    if (key === 'shift') keys.shift = false;
  });

  const size = new THREE.Vector2(window.innerWidth, window.innerHeight);
  tempRenderTarget = new THREE.WebGLRenderTarget(size.x, size.y, {
    minFilter: THREE.LinearFilter,
    magFilter: THREE.LinearFilter,
    format: THREE.RGBAFormat,
  });

  accumRenderTargets[0] = new THREE.WebGLRenderTarget(size.x, size.y, {
    minFilter: THREE.LinearFilter,
    magFilter: THREE.LinearFilter,
    format: THREE.RGBAFormat,
  });
  accumRenderTargets[1] = new THREE.WebGLRenderTarget(size.x, size.y, {
    minFilter: THREE.LinearFilter,
    magFilter: THREE.LinearFilter,
    format: THREE.RGBAFormat,
  });

  const orthoCamera = new THREE.OrthographicCamera(-1, 1, 1, -1, 0, 1);
  const compositeScene = new THREE.Scene();

  const compositeMaterial = new THREE.ShaderMaterial({
    uniforms: {
      tPrev: { value: accumRenderTargets[0].texture },
      tCurr: { value: tempRenderTarget.texture },
      decay: { value: 0.97 }, // 大幅提高decay值，几乎消除拖尾
    },
    vertexShader: `varying vec2 vUv; void main(){vUv = uv; gl_Position = vec4(position,1.0);}`,
    fragmentShader: `uniform sampler2D tPrev; uniform sampler2D tCurr; uniform float decay; varying vec2 vUv; void main(){ vec4 prev = texture2D(tPrev, vUv); vec4 curr = texture2D(tCurr, vUv); gl_FragColor = prev * decay + curr * 0.08; }`,
    transparent: false,
  });

  const quad = new THREE.Mesh(new THREE.PlaneGeometry(2, 2), compositeMaterial);
  compositeScene.add(quad);

  const screenScene = new THREE.Scene();
  const screenMat = new THREE.MeshBasicMaterial({ map: accumRenderTargets[0].texture });
  const screenQuad = new THREE.Mesh(new THREE.PlaneGeometry(2, 2), screenMat);
  screenScene.add(screenQuad);

  try {
    composerScreen = new THREE.EffectComposer(renderer);
    const renderPass = new THREE.RenderPass(screenScene, orthoCamera);
    composerScreen.addPass(renderPass);
    // 调整 Bloom 效果（降低亮度）
    const bloomPass = new THREE.UnrealBloomPass(new THREE.Vector2(window.innerWidth, window.innerHeight), 1.2, 0.15, 0.8);
    bloomPass.threshold = 0.25;
    bloomPass.strength = 0.5;
    bloomPass.radius = 0.4;
    composerScreen.addPass(bloomPass);
  } catch (e) {
    console.warn('composerScreen not available:', e);
    composerScreen = null;
  }

  initScene._composite = { compositeScene, orthoCamera, quad, screenScene, screenMat };

  // ===== 添加鼠标控制事件 =====
  setupMouseControls();
  
  // ===== 加载音乐符号字体 =====
  loadMusicNoteFont();
  
  // ===== 初始化音符专用层 =====
  initMusicNoteLayer();
  
  // ===== 创建星球 =====
  createPlanets(15); // 创建15个星球
  
  // ===== 创建星空背景 =====
  createStarField();

  // 立即设置事件监听器，不等待 initSharedAudio
  window.addEventListener('visPlaylistStateChanged', function(e) {
    isMusicPlaying = e.detail.isPlaying;
    if (isMusicPlaying) {
      evolutionPhase = 1;
    }
  });

  // 监听 visPlaylistSync 就绪事件
  window.addEventListener('visPlaylistSyncReady', function() {
    if (!isSharedAudioMode) {
      setTimeout(() => {
        try {
          initSharedAudio();
        } catch (err) {
          console.error('initSharedAudio 调用失败:', err);
        }
      }, 100);
    }
  });

  if (typeof window.visPlaylistSync !== 'undefined') {
    // 立即初始化共享音频，不等待 checkSharedAudio
    setTimeout(() => {
      try {
        initSharedAudio();
      } catch (err) {
        console.error('initSharedAudio 调用失败:', err);
      }
    }, 500);
  }
}

// ===== 创建星空背景（多层远近不同的星星）=====
function createStarField() {
  // 创建3层星空，每层有不同的距离和大小
  const layers = [
    { count: 3000, size: 0.5, distance: 2000, opacity: 0.3 }, // 远景
    { count: 1500, size: 1.0, distance: 1500, opacity: 0.5 }, // 中景
    { count: 800, size: 1.5, distance: 1000, opacity: 0.7 }   // 近景
  ];
  
  layers.forEach((layer, index) => {
    const geometry = new THREE.BufferGeometry();
    const positions = [];
    const sizes = [];
    const colors = [];
    
    for (let i = 0; i < layer.count; i++) {
      // 在球面上随机分布
      const theta = Math.random() * Math.PI * 2;
      const phi = Math.acos(2 * Math.random() - 1);
      
      const x = layer.distance * Math.sin(phi) * Math.cos(theta);
      const y = layer.distance * Math.sin(phi) * Math.sin(theta);
      const z = layer.distance * Math.cos(phi);
      
      positions.push(x, y, z);
      
      // 随机大小变化
      const size = layer.size * (0.5 + Math.random() * 0.5);
      sizes.push(size);
      
      // 星星颜色（白色到淡蓝色到淡黄色）
      const colorType = Math.random();
      let r, g, b;
      if (colorType < 0.7) {
        // 白色星星
        const brightness = 0.8 + Math.random() * 0.2;
        r = brightness;
        g = brightness;
        b = brightness;
      } else if (colorType < 0.85) {
        // 淡蓝色星星
        r = 0.7 + Math.random() * 0.3;
        g = 0.8 + Math.random() * 0.2;
        b = 1.0;
      } else {
        // 淡黄色星星
        r = 1.0;
        g = 0.9 + Math.random() * 0.1;
        b = 0.7 + Math.random() * 0.3;
      }
      colors.push(r, g, b);
    }
    
    geometry.setAttribute('position', new THREE.Float32BufferAttribute(positions, 3));
    geometry.setAttribute('size', new THREE.Float32BufferAttribute(sizes, 1));
    geometry.setAttribute('color', new THREE.Float32BufferAttribute(colors, 3));
    
    // 创建星星材质 - 禁用深度测试确保星星始终可见
    const material = new THREE.PointsMaterial({
      size: layer.size,
      vertexColors: true,
      transparent: true,
      opacity: layer.opacity,
      sizeAttenuation: true,
      blending: THREE.AdditiveBlending,
      depthWrite: false,  // 不写入深度缓冲
      depthTest: false    // 禁用深度测试，始终显示在最前面
    });
    
    const stars = new THREE.Points(geometry, material);
    scene.add(stars);
    
    starFieldLayers.push({
      mesh: stars,
      distance: layer.distance,
      rotationSpeed: 0.0001 * (index + 1) // 不同层旋转速度不同
    });
  });
  
  console.log('✅ 星空背景创建完成');
}

// ===== 更新星空背景（跟随彗星）=====
function updateStarField() {
  if (starFieldLayers.length === 0) return;
  
  // 获取彗星位置，星空围绕彗星
  const comet = cometParticles[0];
  const targetPos = comet && comet.active ? comet.mesh.position : camera.position;
  
  starFieldLayers.forEach((layer, index) => {
    // 星空缓慢旋转
    layer.mesh.rotation.y += layer.rotationSpeed;
    layer.mesh.rotation.x += layer.rotationSpeed * 0.5;
    
    // 星空跟随彗星移动，始终围绕在彗星周围
    layer.mesh.position.copy(targetPos);
  });
}

// ===== 创建星球纹理（高质量细节）=====
function createPlanetTexture(baseColor, planetType) {
  const canvas = document.createElement('canvas');
  canvas.width = 1024; // 提升纹理分辨率
  canvas.height = 512; // 2:1 比例适合球体
  const ctx = canvas.getContext('2d');

  const color = new THREE.Color(baseColor);
  const r = Math.floor(color.r * 255);
  const g = Math.floor(color.g * 255);
  const b = Math.floor(color.b * 255);

  // 根据星球类型生成不同纹理
  const types = ['rocky', 'gaseous', 'icy', 'volcanic', 'ocean'];
  const type = planetType || types[Math.floor(Math.random() * types.length)];

  // 基础渐变
  const gradient = ctx.createLinearGradient(0, 0, 512, 512);
  gradient.addColorStop(0, `rgb(${Math.min(255, r + 60)}, ${Math.min(255, g + 60)}, ${Math.min(255, b + 60)})`);
  gradient.addColorStop(0.3, `rgb(${r}, ${g}, ${b})`);
  gradient.addColorStop(0.7, `rgb(${Math.max(0, r - 40)}, ${Math.max(0, g - 40)}, ${Math.max(0, b - 40)})`);
  gradient.addColorStop(1, `rgb(${Math.max(0, r - 80)}, ${Math.max(0, g - 80)}, ${Math.max(0, b - 80)})`);
  ctx.fillStyle = gradient;
  ctx.fillRect(0, 0, 1024, 512);

  // 添加高频纹理噪点（表面细节）
  for (let i = 0; i < 20000; i++) {
    const x = Math.random() * 1024;
    const y = Math.random() * 512;
    const size = Math.random() * 2;
    const alpha = Math.random() * 0.15;
    ctx.fillStyle = `rgba(${Math.random() > 0.5 ? 255 : 0}, ${Math.random() > 0.5 ? 255 : 0}, ${Math.random() > 0.5 ? 255 : 0}, ${alpha})`;
    ctx.beginPath();
    ctx.arc(x, y, size, 0, Math.PI * 2);
    ctx.fill();
  }

  // 根据星球类型添加不同细节
  if (type === 'gaseous') {
    // 气态星球 - 添加水平条带和漩涡
    for (let i = 0; i < 25; i++) {
      const y = Math.random() * 512;
      const height = 5 + Math.random() * 30;
      const waveOffset = Math.random() * 20;
      ctx.beginPath();
      ctx.moveTo(0, y);
      for (let x = 0; x < 1024; x += 10) {
        const yOffset = Math.sin(x * 0.02 + waveOffset) * 5;
        ctx.lineTo(x, y + yOffset);
      }
      ctx.lineTo(1024, y + height);
      for (let x = 1024; x > 0; x -= 10) {
        const yOffset = Math.sin(x * 0.02 + waveOffset) * 5;
        ctx.lineTo(x, y + height + yOffset);
      }
      ctx.closePath();
      const alpha = 0.1 + Math.random() * 0.2;
      ctx.fillStyle = `rgba(${r + (Math.random() - 0.5) * 60}, ${g + (Math.random() - 0.5) * 60}, ${b + (Math.random() - 0.5) * 60}, ${alpha})`;
      ctx.fill();
    }
    // 添加大漩涡（类似木星大红斑）
    for (let j = 0; j < 3; j++) {
      const cx = 200 + Math.random() * 600;
      const cy = 100 + Math.random() * 300;
      const radius = 30 + Math.random() * 50;
      const gradient2 = ctx.createRadialGradient(cx, cy, 0, cx, cy, radius);
      gradient2.addColorStop(0, `rgba(${r + 40}, ${g + 40}, ${b + 40}, 0.3)`);
      gradient2.addColorStop(0.5, `rgba(${r}, ${g}, ${b}, 0.2)`);
      gradient2.addColorStop(1, 'rgba(0,0,0,0)');
      ctx.fillStyle = gradient2;
      ctx.beginPath();
      ctx.ellipse(cx, cy, radius, radius * 0.6, Math.random() * Math.PI, 0, Math.PI * 2);
      ctx.fill();
    }
  } else if (type === 'rocky') {
    // 岩石星球 - 添加陨石坑和山脉阴影
    // 陨石坑
    for (let i = 0; i < 15; i++) {
      const cx = Math.random() * 1024;
      const cy = Math.random() * 512;
      const craterRadius = 10 + Math.random() * 40;
      // 坑壁
      const craterGradient = ctx.createRadialGradient(cx, cy, craterRadius * 0.3, cx, cy, craterRadius);
      craterGradient.addColorStop(0, `rgba(${r - 60}, ${g - 60}, ${b - 60}, 0.8)`);
      craterGradient.addColorStop(0.7, `rgba(${r - 30}, ${g - 30}, ${b - 30}, 0.5)`);
      craterGradient.addColorStop(1, `rgba(${r}, ${g}, ${b}, 0)`);
      ctx.fillStyle = craterGradient;
      ctx.beginPath();
      ctx.arc(cx, cy, craterRadius, 0, Math.PI * 2);
      ctx.fill();
      // 坑底阴影
      const bottomGradient = ctx.createRadialGradient(cx - craterRadius * 0.2, cy - craterRadius * 0.2, 0, cx, cy, craterRadius * 0.5);
      bottomGradient.addColorStop(0, `rgba(${r - 80}, ${g - 80}, ${b - 80}, 0.5)`);
      bottomGradient.addColorStop(1, 'rgba(0,0,0,0)');
      ctx.fillStyle = bottomGradient;
      ctx.beginPath();
      ctx.arc(cx, cy, craterRadius * 0.5, 0, Math.PI * 2);
      ctx.fill();
    }
    // 山脊阴影
    for (let i = 0; i < 8; i++) {
      const startX = Math.random() * 1024;
      const startY = Math.random() * 512;
      ctx.beginPath();
      ctx.moveTo(startX, startY);
      for (let j = 0; j < 5; j++) {
        ctx.lineTo(startX + j * 30, startY + (Math.random() - 0.5) * 40);
      }
      ctx.strokeStyle = `rgba(0, 0, 0, 0.2)`;
      ctx.lineWidth = 2 + Math.random() * 3;
      ctx.stroke();
    }
  } else if (type === 'icy') {
    // 冰球 - 添加冰裂缝和反射
    for (let i = 0; i < 30; i++) {
      const x1 = Math.random() * 1024;
      const y1 = Math.random() * 512;
      const angle = Math.random() * Math.PI * 2;
      const length = 50 + Math.random() * 150;
      ctx.beginPath();
      ctx.moveTo(x1, y1);
      ctx.lineTo(x1 + Math.cos(angle) * length, y1 + Math.sin(angle) * length);
      ctx.strokeStyle = `rgba(200, 230, 255, ${0.3 + Math.random() * 0.4})`;
      ctx.lineWidth = 1 + Math.random() * 2;
      ctx.stroke();
    }
    // 冰原
    for (let i = 0; i < 10; i++) {
      const x = Math.random() * 1024;
      const y = Math.random() * 512;
      const radius = 20 + Math.random() * 60;
      const iceGradient = ctx.createRadialGradient(x, y, 0, x, y, radius);
      iceGradient.addColorStop(0, `rgba(255, 255, 255, ${0.2 + Math.random() * 0.3})`);
      iceGradient.addColorStop(1, 'rgba(200, 230, 255, 0)');
      ctx.fillStyle = iceGradient;
      ctx.beginPath();
      ctx.arc(x, y, radius, 0, Math.PI * 2);
      ctx.fill();
    }
  } else if (type === 'volcanic') {
    // 火山星球 - 添加熔岩流和火山口
    for (let i = 0; i < 10; i++) {
      const x = Math.random() * 1024;
      const y = Math.random() * 512;
      const lavaRadius = 15 + Math.random() * 40;
      const lavaGradient = ctx.createRadialGradient(x, y, 0, x, y, lavaRadius);
      lavaGradient.addColorStop(0, `rgba(255, ${150 + Math.random() * 100}, 0, 0.8)`);
      lavaGradient.addColorStop(0.5, `rgba(255, ${50 + Math.random() * 100}, 0, 0.4)`);
      lavaGradient.addColorStop(1, 'rgba(100, 0, 0, 0)');
      ctx.fillStyle = lavaGradient;
      ctx.beginPath();
      ctx.arc(x, y, lavaRadius, 0, Math.PI * 2);
      ctx.fill();
    }
    // 熔岩裂缝
    for (let i = 0; i < 15; i++) {
      const x1 = Math.random() * 1024;
      const y1 = Math.random() * 512;
      ctx.beginPath();
      ctx.moveTo(x1, y1);
      let currentX = x1, currentY = y1;
      for (let j = 0; j < 10; j++) {
        currentX += (Math.random() - 0.5) * 60;
        currentY += (Math.random() - 0.5) * 30;
        ctx.lineTo(currentX, currentY);
      }
      ctx.strokeStyle = `rgba(255, ${50 + Math.random() * 100}, 0, ${0.5 + Math.random() * 0.5})`;
      ctx.lineWidth = 2 + Math.random() * 4;
      ctx.stroke();
    }
  } else if (type === 'ocean') {
    // 海洋星球 - 添加波浪和云层
    for (let i = 0; i < 20; i++) {
      const y = Math.random() * 512;
      const waveHeight = 5 + Math.random() * 15;
      ctx.beginPath();
      ctx.moveTo(0, y);
      for (let x = 0; x < 1024; x += 20) {
        const yOffset = Math.sin(x * 0.03 + i) * waveHeight;
        ctx.lineTo(x, y + yOffset);
      }
      ctx.strokeStyle = `rgba(100, 180, 255, ${0.2 + Math.random() * 0.3})`;
      ctx.lineWidth = 1 + Math.random() * 2;
      ctx.stroke();
    }
    // 云层
    for (let i = 0; i < 8; i++) {
      const x = Math.random() * 1024;
      const y = Math.random() * 512;
      const cloudWidth = 100 + Math.random() * 200;
      const cloudHeight = 20 + Math.random() * 40;
      const cloudGradient = ctx.createRadialGradient(x, y, 0, x, y, cloudWidth / 2);
      cloudGradient.addColorStop(0, `rgba(255, 255, 255, ${0.2 + Math.random() * 0.2})`);
      cloudGradient.addColorStop(1, 'rgba(255, 255, 255, 0)');
      ctx.fillStyle = cloudGradient;
      ctx.beginPath();
      ctx.ellipse(x, y, cloudWidth / 2, cloudHeight / 2, 0, 0, Math.PI * 2);
      ctx.fill();
    }
  }

  // 添加全局云层（所有星球都有大气层效果）
  for (let i = 0; i < 5; i++) {
    const x = Math.random() * 1024;
    const y = Math.random() * 512;
    const cloudRadius = 50 + Math.random() * 100;
    const cloudGradient = ctx.createRadialGradient(x, y, 0, x, y, cloudRadius);
    cloudGradient.addColorStop(0, `rgba(255, 255, 255, ${0.05 + Math.random() * 0.1})`);
    cloudGradient.addColorStop(1, 'rgba(255, 255, 255, 0)');
    ctx.fillStyle = cloudGradient;
    ctx.beginPath();
    ctx.arc(x, y, cloudRadius, 0, Math.PI * 2);
    ctx.fill();
  }

  // 添加边缘暗角（球体深度感）
  const vignetteGradient = ctx.createRadialGradient(512, 256, 200, 512, 256, 600);
  vignetteGradient.addColorStop(0, 'rgba(0,0,0,0)');
  vignetteGradient.addColorStop(0.5, 'rgba(0,0,0,0.1)');
  vignetteGradient.addColorStop(1, 'rgba(0,0,0,0.4)');
  ctx.fillStyle = vignetteGradient;
  ctx.fillRect(0, 0, 1024, 512);

  const texture = new THREE.CanvasTexture(canvas);
  texture.wrapS = THREE.RepeatWrapping;
  texture.wrapT = THREE.ClampToEdgeWrapping;
  return texture;
}

// ===== 创建星球系统 =====
function createPlanets(count) {
  for (let i = 0; i < count; i++) {
    createSinglePlanet();
  }
  console.log(`✅ 创建了 ${count} 个星球`);
}

// ===== 创建单个星球 =====
function createSinglePlanet() {
  // 随机大小：15-100
  const radius = 15 + Math.random() * 85;

  // 随机位置：在彗星周围动态生成
  const comet = cometParticles[0];
  let x, y, z;

  if (comet && comet.active) {
    // 在彗星前方或周围生成
    const distance = 300 + Math.random() * 500;
    const angle1 = Math.random() * Math.PI * 2;
    const angle2 = (Math.random() - 0.5) * Math.PI;

    x = comet.mesh.position.x + Math.cos(angle1) * Math.cos(angle2) * distance;
    y = comet.mesh.position.y + Math.sin(angle2) * distance;
    z = comet.mesh.position.z + Math.sin(angle1) * Math.cos(angle2) * distance;
  } else {
    // 默认位置
    x = (Math.random() - 0.5) * 1500;
    y = (Math.random() - 0.5) * 800;
    z = (Math.random() - 0.5) * 800;
  }

  // 星球类型：岩石、气态、冰冻、火山、海洋
  const planetTypes = ['rocky', 'gaseous', 'icy', 'volcanic', 'ocean'];
  const planetType = planetTypes[Math.floor(Math.random() * planetTypes.length)];

  // 根据类型调整颜色范围
  let hue, saturation, lightness;
  switch (planetType) {
    case 'rocky':
      // 岩石星球：棕、灰、橙红
      hue = Math.random() * 0.1 + 0.05; // 红橙黄
      saturation = 0.4 + Math.random() * 0.3;
      lightness = 0.3 + Math.random() * 0.2;
      break;
    case 'gaseous':
      // 气态星球：红橙黄褐
      hue = Math.random() * 0.15 + 0.05;
      saturation = 0.6 + Math.random() * 0.3;
      lightness = 0.4 + Math.random() * 0.2;
      break;
    case 'icy':
      // 冰球：蓝白
      hue = Math.random() * 0.2 + 0.5;
      saturation = 0.3 + Math.random() * 0.4;
      lightness = 0.6 + Math.random() * 0.2;
      break;
    case 'volcanic':
      // 火山星球：深红黑
      hue = Math.random() * 0.05;
      saturation = 0.7 + Math.random() * 0.3;
      lightness = 0.2 + Math.random() * 0.2;
      break;
    case 'ocean':
      // 海洋星球：蓝绿
      hue = Math.random() * 0.2 + 0.45;
      saturation = 0.5 + Math.random() * 0.3;
      lightness = 0.3 + Math.random() * 0.2;
      break;
    default:
      hue = Math.random();
      saturation = 0.5 + Math.random() * 0.5;
      lightness = 0.4 + Math.random() * 0.3;
  }

  const color = new THREE.Color().setHSL(hue, saturation, lightness);

  // 创建纹理
  const texture = createPlanetTexture(color.getHex(), planetType);

  // 创建星球几何体（更高细分）
  const geometry = new THREE.SphereGeometry(radius, 64, 64);

  // 创建材质（使用 MeshPhongMaterial 以获得更好的光照效果）
  const material = new THREE.MeshPhongMaterial({
    map: texture,
    transparent: true,
    opacity: 0.9,
    shininess: 10,
    specular: new THREE.Color(0x333333)
  });

  const planet = new THREE.Mesh(geometry, material);
  planet.position.set(x, y, z);

  // 添加多层光晕效果
  for (let i = 0; i < 3; i++) {
    const glowRadius = radius * (1.2 + i * 0.2);
    const glowGeometry = new THREE.SphereGeometry(glowRadius, 32, 32);
    const glowMaterial = new THREE.MeshBasicMaterial({
      color: color,
      transparent: true,
      opacity: 0.06 - i * 0.015,
      side: THREE.BackSide
    });
    const glow = new THREE.Mesh(glowGeometry, glowMaterial);
    planet.add(glow);
  }

  // 根据星球类型添加特定效果
  if (planetType === 'gaseous') {
    // 气态星球添加更厚的光晕
    const outerGlowGeometry = new THREE.SphereGeometry(radius * 1.8, 32, 32);
    const outerGlowMaterial = new THREE.MeshBasicMaterial({
      color: color,
      transparent: true,
      opacity: 0.03,
      side: THREE.BackSide
    });
    const outerGlow = new THREE.Mesh(outerGlowGeometry, outerGlowMaterial);
    planet.add(outerGlow);
  }
  
  // 30%概率添加光环
  if (Math.random() > 0.7) {
    const ringInnerRadius = radius * 1.5;
    const ringOuterRadius = radius * (2.5 + Math.random() * 2);
    const ringGeometry = new THREE.RingGeometry(ringInnerRadius, ringOuterRadius, 64);
    const ringMaterial = new THREE.MeshBasicMaterial({
      color: color,
      transparent: true,
      opacity: 0.2,
      side: THREE.DoubleSide
    });
    const ring = new THREE.Mesh(ringGeometry, ringMaterial);
    ring.rotation.x = Math.PI / 2;
    ring.rotation.z = Math.random() * Math.PI;
    planet.add(ring);
  }
  
  scene.add(planet);
  
  // 保存星球信息
  const planetData = {
    mesh: planet,
    radius: radius,
    position: new THREE.Vector3(x, y, z),
    createdAt: Date.now()
  };
  
  planets.push(planetData);
  return planetData;
}

// ===== 更新星球系统（动态生成和清理）=====
function updatePlanets() {
  const comet = cometParticles[0];
  if (!comet || !comet.active) return;
  
  // 清理远离彗星的星球
  for (let i = planets.length - 1; i >= 0; i--) {
    const planet = planets[i];
    const distance = planet.position.distanceTo(comet.mesh.position);
    
    // 如果星球离彗星太远，移除它
    if (distance > 1500) {
      scene.remove(planet.mesh);
      planet.mesh.geometry.dispose();
      planet.mesh.material.dispose();
      planets.splice(i, 1);
    }
  }
  
  // 动态生成新星球，保持一定数量的星球
  const targetPlanetCount = 20;
  if (planets.length < targetPlanetCount) {
    // 检查彗星附近是否有足够空间
    let nearbyPlanets = 0;
    for (const planet of planets) {
      const distance = planet.position.distanceTo(comet.mesh.position);
      if (distance < 800) nearbyPlanets++;
    }
    
    // 如果附近星球不足，生成新的
    if (nearbyPlanets < 8 && Math.random() > 0.7) {
      createSinglePlanet();
    }
  }
}

// ===== 初始化音符专用层 =====
function initMusicNoteLayer() {
  // 创建独立的场景
  musicNoteLayer = new THREE.Scene();
  
  // 使用与主场景相同的相机
  musicNoteCamera = camera;
  
  console.log('✅ 音符专用层初始化完成');
}

// ===== 加载音乐符号字体（已弃用，使用CanvasTexture替代）=====
function loadMusicNoteFont() {
  // 不再加载字体，使用CanvasTexture绘制音符
  console.log('✅ 使用CanvasTexture绘制音符');
}

// ===== 创建音符纹理 =====
function createNoteTexture(note, color) {
  const canvas = document.createElement('canvas');
  // 降低分辨率以提高性能
  canvas.width = 256;
  canvas.height = 256;
  const ctx = canvas.getContext('2d');

  // 清除画布
  ctx.clearRect(0, 0, 256, 256);

  // 简化发光效果，减少绘制次数
  ctx.shadowColor = color;
  ctx.shadowBlur = 30;
  ctx.font = 'bold 160px Arial, sans-serif';
  ctx.textAlign = 'center';
  ctx.textBaseline = 'middle';
  ctx.fillStyle = color;
  ctx.globalAlpha = 0.6;
  ctx.fillText(note, 128, 128);

  // 绘制核心音符
  ctx.shadowBlur = 0;
  ctx.globalAlpha = 1.0;
  ctx.fillStyle = '#ffffff';
  ctx.fillText(note, 128, 128);

  const texture = new THREE.CanvasTexture(canvas);
  texture.needsUpdate = true;
  return texture;
}

// ===== 创建3D音符粒子（使用平面+纹理，沿着脉冲环轨迹扩散）=====
function createMusicNoteParticle(centerPos, audioIntensity, angle, ringRadius) {
  // 随机选择一个音乐符号
  const note = MUSIC_NOTES[Math.floor(Math.random() * MUSIC_NOTES.length)];
  
  // 根据音乐强度计算颜色
  const hue = 0.5 + audioIntensity * 0.3; // 蓝到紫色
  const color = new THREE.Color().setHSL(hue, 0.9, 0.5 + audioIntensity * 0.3);
  const colorString = '#' + color.getHexString();
  
  // 创建纹理
  const texture = createNoteTexture(note, colorString);
  
  // 创建平面几何体 - 适中的尺寸
  const size = 12 + audioIntensity * 18; // 大小随音乐强度变化 (12-30)
  const geometry = new THREE.PlaneGeometry(size, size);
  
  // 创建材质
  const material = new THREE.MeshBasicMaterial({
    map: texture,
    transparent: true,
    opacity: 0.8,
    side: THREE.DoubleSide,
    depthWrite: false
  });
  
  const mesh = new THREE.Mesh(geometry, material);
  
  // 初始位置在中心
  mesh.position.copy(centerPos);
  
  // 让音符面向相机（billboard效果）
  mesh.lookAt(camera.position);
  
  // 添加到音符专用层
  if (musicNoteLayer) {
    musicNoteLayer.add(mesh);
  } else {
    scene.add(mesh);
  }
  
  return {
    mesh: mesh,
    centerPos: centerPos.clone(), // 环的中心位置
    angle: angle, // 在环上的角度
    baseRadius: ringRadius, // 基础半径
    audioIntensity: audioIntensity,
    expandProgress: 0, // 扩散进度
    expandSpeed: 0.3 + audioIntensity * 0.4, // 扩散速度
    note: note // 保存音符类型
  };
}

// ===== 更新音符粒子（沿着脉冲环轨迹扩散）=====
function updateMusicNoteParticles(deltaTime) {
  for (let i = musicNoteParticles.length - 1; i >= 0; i--) {
    const particle = musicNoteParticles[i];
    
    // 更新扩散进度
    particle.expandProgress += particle.expandSpeed * deltaTime;
    
    // 限制最大扩散进度（像脉冲环一样保持在最终位置）
    if (particle.expandProgress > 1.0) {
      particle.expandProgress = 1.0;
    }
    
    // 计算当前半径（从0扩散到baseRadius）
    const currentRadius = particle.baseRadius * particle.expandProgress;
    
    // 更新位置（在YZ平面的圆环上）
    const y = Math.cos(particle.angle) * currentRadius;
    const z = Math.sin(particle.angle) * currentRadius;
    particle.mesh.position.set(
      particle.centerPos.x,
      particle.centerPos.y + y,
      particle.centerPos.z + z
    );
    
    // 让音符始终面向相机（billboard效果）
    particle.mesh.lookAt(camera.position);
    
    // 透明度 - 扩散过程中保持可见
    particle.mesh.material.opacity = 0.8 * (1.0 - particle.expandProgress * 0.2);
    
    // 大小随扩散稍微变化
    const scale = 0.5 + particle.expandProgress * 0.5;
    particle.mesh.scale.set(scale, scale, scale);
  }
  
  // 渲染音符专用层
  if (musicNoteLayer && renderer && musicNoteCamera) {
    renderer.autoClear = false;
    renderer.render(musicNoteLayer, musicNoteCamera);
    renderer.autoClear = true;
  }
}

// ===== 鼠标控制设置 =====
function setupMouseControls() {
  const canvas = document.getElementById('canvas');
  if (!canvas) {
    console.error('Canvas element not found!');
    return;
  }
  console.log('Mouse controls initialized');
  
  // 鼠标按下
  canvas.addEventListener('mousedown', (e) => {
    if (!isCameraControlEnabled) return;
    isMouseDown = true;
    mouseX = e.clientX;
    mouseY = e.clientY;
  });
  
  // 鼠标释放
  canvas.addEventListener('mouseup', () => {
    isMouseDown = false;
  });
  
  // 鼠标离开画布
  canvas.addEventListener('mouseleave', () => {
    isMouseDown = false;
  });
  
  // 鼠标移动
  canvas.addEventListener('mousemove', (e) => {
    if (!isCameraControlEnabled || !isMouseDown) return;
    
    const deltaX = e.clientX - mouseX;
    const deltaY = e.clientY - mouseY;
    
    // 更新相机角度
    cameraAngleX += deltaX * 0.005;
    cameraAngleY += deltaY * 0.005;
    
    // 限制垂直角度，避免翻转
    cameraAngleY = Math.max(-Math.PI / 2.5, Math.min(Math.PI / 2.5, cameraAngleY));
    
    mouseX = e.clientX;
    mouseY = e.clientY;
    
    // 不在这里更新相机位置，让 animate 函数来处理
    // 这样相机会始终跟随彗星
  });
  
  // 触摸支持（移动端）
  canvas.addEventListener('touchstart', (e) => {
    if (!isCameraControlEnabled) return;
    if (e.touches.length === 1) {
      isMouseDown = true;
      mouseX = e.touches[0].clientX;
      mouseY = e.touches[0].clientY;
    }
  });
  
  canvas.addEventListener('touchend', () => {
    isMouseDown = false;
  });
  
  canvas.addEventListener('touchmove', (e) => {
    if (!isMouseDown || e.touches.length !== 1) return;
    e.preventDefault();
    
    const deltaX = e.touches[0].clientX - mouseX;
    const deltaY = e.touches[0].clientY - mouseY;
    
    cameraAngleX += deltaX * 0.005;
    cameraAngleY += deltaY * 0.005;
    cameraAngleY = Math.max(-Math.PI / 2.5, Math.min(Math.PI / 2.5, cameraAngleY));
    
    mouseX = e.touches[0].clientX;
    mouseY = e.touches[0].clientY;
    
    // 不在这里更新相机位置，让 animate 函数来处理
  });
  
  // 鼠标滚轮缩放
  canvas.addEventListener('wheel', (e) => {
    if (!isCameraControlEnabled) return;
    e.preventDefault();
    
    // 根据滚轮方向调整相机距离
    const zoomSpeed = 5;
    cameraRadius += e.deltaY > 0 ? zoomSpeed : -zoomSpeed;
    
    // 限制缩放范围
    cameraRadius = Math.max(50, Math.min(300, cameraRadius));
    
    // 不在这里更新相机位置，让 animate 函数来处理
  }, { passive: false });
}

// ===== 更新相机位置 =====
function updateCameraPosition() {
  // 使用球坐标计算相机位置
  camera.position.x = cameraRadius * Math.sin(cameraAngleX) * Math.cos(cameraAngleY);
  camera.position.y = cameraRadius * Math.sin(cameraAngleY);
  camera.position.z = cameraRadius * Math.cos(cameraAngleX) * Math.cos(cameraAngleY);
  
  // 相机始终看向原点
  camera.lookAt(0, 0, 0);
}

// ===== 创建彗星粒子系统（初始单粒子 + 尾迹） =====
function createCometSystem() {
  // 彗星头部 - 圆锥形状，指向运动方向（向右）
  const cometGeometry = new THREE.ConeGeometry(2, 6, 16);
  const cometMaterial = new THREE.MeshBasicMaterial({
    color: 0x00d4ff,
    transparent: true,
    opacity: 1,
  });
  const comet = new THREE.Mesh(cometGeometry, cometMaterial);
  // 旋转圆锥使其指向右侧（运动方向）
  comet.rotation.z = -Math.PI / 2;
  comet.position.set(-300, 0, 0);
  scene.add(comet);

  cometParticles.push({
    mesh: comet,
    velocity: { x: 0.6, y: 0, z: 0 },
    trail: [],
    active: true
  });

  // 创建连贯的尾迹线条
  const trailLineGeometry = new THREE.BufferGeometry();
  const trailPositions = new Float32Array(100 * 3);
  trailLineGeometry.setAttribute('position', new THREE.BufferAttribute(trailPositions, 3));
  
  const trailLineMaterial = new THREE.LineBasicMaterial({
    color: 0x00aaff,
    transparent: true,
    opacity: 0.6,
    blending: THREE.AdditiveBlending,
    linewidth: 3
  });
  
  const cometTrailLine = new THREE.Line(trailLineGeometry, trailLineMaterial);
  cometTrailLine.frustumCulled = false;
  scene.add(cometTrailLine);

  trailParticles.push({
    mesh: cometTrailLine,
    type: 'line',
    active: true
  });
}

// ===== 创建从彗星向外扩散的粒子系统 =====
let explosionParticles = [];

function createVortexSystem() {
  const particleCount = 200;

  for (let i = 0; i < particleCount; i++) {
    const particleGeometry = new THREE.SphereGeometry(0.5 + Math.random() * 0.8, 6, 6);
    const hue = 0.5 + Math.random() * 0.2;
    const particleMaterial = new THREE.MeshBasicMaterial({
      color: new THREE.Color().setHSL(hue, 0.9, 0.6),
      transparent: true,
      opacity: 0,
    });

    const particle = new THREE.Mesh(particleGeometry, particleMaterial);
    // 初始位置在彗星位置
    particle.position.set(-300, 0, 0);
    scene.add(particle);

    // 随机扩散方向（球形分布）
    const theta = Math.random() * Math.PI * 2;
    const phi = Math.acos(2 * Math.random() - 1);
    const speed = 0.5 + Math.random() * 1.5;

    explosionParticles.push({
      mesh: particle,
      velocity: {
        x: Math.sin(phi) * Math.cos(theta) * speed,
        y: Math.sin(phi) * Math.sin(theta) * speed,
        z: Math.cos(phi) * speed
      },
      basePosition: { x: -300, y: 0, z: 0 },
      distance: 0,
      maxDistance: 50 + Math.random() * 100,
      active: false,
      delay: Math.random() * 2,
      targetOpacity: 0.4 + Math.random() * 0.4
    });
  }
}

// ===== 创建浮动粒子背景 =====
function createParticles(count) {
  const particleGeometry = new THREE.BufferGeometry();
  const particlePositions = new Float32Array(count * 3);

  for (let i = 0; i < count * 3; i += 3) {
    particlePositions[i] = (Math.random() - 0.5) * 800;
    particlePositions[i + 1] = (Math.random() - 0.5) * 800;
    particlePositions[i + 2] = (Math.random() - 0.5) * 800;
  }

  particleGeometry.setAttribute('position', new THREE.BufferAttribute(particlePositions, 3));

  const particleMaterial = new THREE.PointsMaterial({
    color: 0xaabbdd,
    size: 0.8,
    sizeAttenuation: true,
    transparent: true,
    opacity: 0.8,
    blending: THREE.AdditiveBlending,
  });

  const particleSystem = new THREE.Points(particleGeometry, particleMaterial);
  scene.add(particleSystem);

  particles.push({
    mesh: particleSystem,
    velocities: Array(count).fill(0).map(() => ({
      x: (Math.random() - 0.5) * 0.5,
      y: (Math.random() - 0.5) * 0.5,
      z: (Math.random() - 0.5) * 0.5,
    })),
  });
}

// ===== 创建频谱条形 =====
function createSpectrumBars(count) {
  for (let i = 0; i < count; i++) {
    const angle = (i / count) * Math.PI * 2;
    const x = Math.cos(angle) * 120;
    const z = Math.sin(angle) * 120;

    const barGeometry = new THREE.BoxGeometry(3, 1, 3);
    const barMaterial = new THREE.MeshStandardMaterial({
      emissive: new THREE.Color().setHSL(i / count, 1, 0.5),
      emissiveIntensity: 1.5,
      color: new THREE.Color().setHSL(i / count, 1, 0.3),
      transparent: true,
      opacity: 0,
    });

    const bar = new THREE.Mesh(barGeometry, barMaterial);
    bar.position.set(x, 0, z);
    bar.rotation.y = angle + Math.PI / 2;
    bar.castShadow = true;
    bar.visible = false;
    scene.add(bar);

    spectrumBars.push({
      mesh: bar,
      angle,
      baseHeight: 1,
      maxHeight: 80,
      targetOpacity: 0.8,
    });
  }
}

// ===== 创建轨迹爆发粒子系统 - GPU 加速 =====

// 创建轨迹线
function createTrailLine() {
  const geometry = new THREE.BufferGeometry();
  const positions = new Float32Array(MAX_TRAIL_HISTORY * 3);
  
  geometry.setAttribute('position', new THREE.BufferAttribute(positions, 3));
  
  const material = new THREE.LineBasicMaterial({
    color: 0x00aaff,
    transparent: true,
    opacity: 0.3,
    blending: THREE.AdditiveBlending
  });
  
  trailLineMesh = new THREE.Line(geometry, material);
  trailLineMesh.frustumCulled = false; // 防止被视锥体裁剪
  scene.add(trailLineMesh);
}

// 更新轨迹线
function updateTrailLine() {
  if (!trailLineMesh || cometTrailHistory.length < 2) return;
  
  const positions = trailLineMesh.geometry.attributes.position.array;
  
  for (let i = 0; i < cometTrailHistory.length; i++) {
    const point = cometTrailHistory[i];
    positions[i * 3] = point.x;
    positions[i * 3 + 1] = point.y;
    positions[i * 3 + 2] = point.z;
  }
  
  // 将未使用的点设置到最后一个有效位置
  for (let i = cometTrailHistory.length; i < MAX_TRAIL_HISTORY; i++) {
    const lastPoint = cometTrailHistory[cometTrailHistory.length - 1];
    positions[i * 3] = lastPoint.x;
    positions[i * 3 + 1] = lastPoint.y;
    positions[i * 3 + 2] = lastPoint.z;
  }
  
  trailLineMesh.geometry.attributes.position.needsUpdate = true;
  trailLineMesh.geometry.setDrawRange(0, cometTrailHistory.length);
}

// 创建脉冲环（从彗星中心爆发，大小随音乐变化）
function createPulseRing(position, audioIntensity) {
  // 根据密度配置计算粒子数量
  const density = config.ringDensity || 50;
  const particleCount = Math.floor(200 + density * 16); // 200-1800
  const intensity = config.ringIntensity || 1.0;

  const geometry = new THREE.BufferGeometry();

  const positions = new Float32Array(particleCount * 3);
  const colors = new Float32Array(particleCount * 3);
  const sizes = new Float32Array(particleCount);
  const angles = new Float32Array(particleCount);

  for (let i = 0; i < particleCount; i++) {
    const angle = Math.random() * Math.PI * 2;
    angles[i] = angle;

    // 初始位置在中心
    positions[i * 3] = position.x;
    positions[i * 3 + 1] = position.y;
    positions[i * 3 + 2] = position.z;

    // 颜色
    const hue = 0.55 + Math.random() * 0.1;
    const color = new THREE.Color().setHSL(hue, 0.9, 0.6);
    colors[i * 3] = color.r;
    colors[i * 3 + 1] = color.g;
    colors[i * 3 + 2] = color.b;

    // 大小 - 受强度影响
    sizes[i] = (1.0 + Math.random() * 2.0) * intensity;
  }

  geometry.setAttribute('position', new THREE.BufferAttribute(positions, 3));
  geometry.setAttribute('customColor', new THREE.BufferAttribute(colors, 3));
  geometry.setAttribute('size', new THREE.BufferAttribute(sizes, 1));
  geometry.setAttribute('angle', new THREE.BufferAttribute(angles, 1));

  const material = new THREE.ShaderMaterial({
    uniforms: {
      time: { value: 0 },
      centerPos: { value: position.clone() },
      audioIntensity: { value: audioIntensity },
      expandProgress: { value: 0 },
      pointTexture: { value: createParticleTexture() },
      ringIntensity: { value: intensity }
    },
    vertexShader: `
      uniform float time;
      uniform vec3 centerPos;
      uniform float audioIntensity;
      uniform float expandProgress;
      uniform float ringIntensity;
      
      attribute float size;
      attribute vec3 customColor;
      attribute float angle;
      
      varying vec3 vColor;
      varying float vAlpha;
      
      void main() {
        vColor = customColor;
        
        // 基础半径随音乐强度变化（更明显的大小波动）
        // 音乐强度 0.05-0.3 时，半径 1-10（很小）
        // 音乐强度 0.3-0.6 时，半径 10-40（中等）
        // 音乐强度 0.6-1.0 时，半径 40-180（很大）
        float baseRadius;
        if (audioIntensity < 0.3) {
          baseRadius = 1.0 + (audioIntensity - 0.05) / 0.25 * 9.0;
        } else if (audioIntensity < 0.6) {
          baseRadius = 10.0 + (audioIntensity - 0.3) / 0.3 * 30.0;
        } else {
          baseRadius = 40.0 + (audioIntensity - 0.6) / 0.4 * 140.0;
        }
        // 最终半径直接由音乐强度决定，与 baseRadius 无关
        // 小音乐：最终半径 3-15，大音乐：最终半径 15-180
        float finalRadius;
        if (audioIntensity < 0.3) {
          finalRadius = 3.0 + audioIntensity / 0.3 * 12.0; // 3-15
        } else if (audioIntensity < 0.6) {
          finalRadius = 15.0 + (audioIntensity - 0.3) / 0.3 * 35.0; // 15-50
        } else {
          finalRadius = 50.0 + (audioIntensity - 0.6) / 0.4 * 130.0; // 50-180
        }
        
        // 当前半径 = 最终半径 * 扩散进度（所有环都按同样进度扩散）
        float currentRadius = finalRadius * expandProgress;
        
        // 计算环上位置（YZ 平面）
        float y = cos(angle) * currentRadius;
        float z = sin(angle) * currentRadius;
        
        vec3 pos = centerPos + vec3(0.0, y, z);

        vec4 mvPosition = modelViewMatrix * vec4(pos, 1.0);
        gl_Position = projectionMatrix * mvPosition;
        gl_PointSize = size * (300.0 / -mvPosition.z);

        // 透明度 - 扩散过程中保持可见，音乐强度越高越亮，受强度参数影响
        vAlpha = (0.4 + audioIntensity * 0.4 * ringIntensity) * (1.0 - expandProgress * 0.2);
      }
    `,
    fragmentShader: `
      uniform sampler2D pointTexture;
      uniform float ringIntensity;

      varying vec3 vColor;
      varying float vAlpha;

      void main() {
        vec2 coord = gl_PointCoord - vec2(0.5);
        float dist = length(coord);

        if (dist > 0.5) discard;

        // 应用强度参数到颜色亮度
        float brightness = ringIntensity;
        vec3 brightColor = vColor * brightness;
        float alpha = (0.5 - dist) * 2.0 * vAlpha;
        gl_FragColor = vec4(brightColor, alpha);
      }
    `,
    blending: THREE.AdditiveBlending,
    depthTest: false,
    transparent: true
  });
  
  const particles = new THREE.Points(geometry, material);
  scene.add(particles);
  
  return {
    mesh: particles,
    birthTime: Date.now(),
    centerPos: position.clone(),
    audioIntensity: audioIntensity,
    expandDuration: 2.0 // 扩散持续2秒
  };
}

// 创建粒子纹理
function createParticleTexture() {
  const canvas = document.createElement('canvas');
  canvas.width = 64;
  canvas.height = 64;
  const ctx = canvas.getContext('2d');
  
  const gradient = ctx.createRadialGradient(32, 32, 0, 32, 32, 32);
  gradient.addColorStop(0, 'rgba(255, 255, 255, 1)');
  gradient.addColorStop(0.4, 'rgba(200, 240, 255, 0.8)');
  gradient.addColorStop(1, 'rgba(100, 200, 255, 0)');
  
  ctx.fillStyle = gradient;
  ctx.fillRect(0, 0, 64, 64);
  
  return new THREE.CanvasTexture(canvas);
}

// 更新所有脉冲环
function updatePulseRings(deltaTime) {
  const now = Date.now();
  
  for (let i = pulseRings.length - 1; i >= 0; i--) {
    const ring = pulseRings[i];
    const age = (now - ring.birthTime) / 1000; // 秒
    
    // 计算扩散进度（0 到 1）
    const expandProgress = Math.min(age / ring.expandDuration, 1.0);
    
    // 更新 shader uniform
    ring.mesh.material.uniforms.expandProgress.value = expandProgress;
    ring.mesh.material.uniforms.time.value += deltaTime;
    
    // 如果扩散完成且已经存在一段时间，可以淡出（可选）
    // 这里我们让环一直存在，不淡出
  }
}

function createPulseRings(count) {
  // 初始化轨迹线
  createTrailLine();
}

// ===== 全局状态 =====
let isMusicPlaying = false; // 音乐是否正在播放

// ===== 音频处理 =====
function initAudio() {
  if (isAudioInitialized) return;

  try {
    const AudioContextClass = window.AudioContext || window.webkitAudioContext;
    audioContext = new AudioContextClass();

    if (audioContext.state === 'suspended') {
      audioContext.resume();
    }

    analyser = audioContext.createAnalyser();
    analyser.fftSize = 256;

    audio = new Audio();
    audio.crossOrigin = 'anonymous';

    setTimeout(() => {
      try {
        if (audioContext && analyser && audio) {
          const source = audioContext.createMediaElementSource(audio);
          source.connect(analyser);
          analyser.connect(audioContext.destination);
        }
      } catch (err) {
        console.warn('音频连接延迟重试', err);
      }
    }, 100);

    const bufferLength = analyser.frequencyBinCount;
    dataArray = new Uint8Array(bufferLength);

    isAudioInitialized = true;
    console.log('✅ 音频系统初始化');
  } catch (error) {
    console.error('❌ 音频初始化失败:', error);
  }
}

// ===== 共享音频模式初始化 =====
function initSharedAudio() {
  if (isSharedAudioMode) return;

  try {
    const AudioContextClass = window.AudioContext || window.webkitAudioContext;
    audioContext = new AudioContextClass();
    // 将 audioContext 暴露到 window 对象，以便其他脚本访问
    window.audioContext = audioContext;

    if (audioContext.state === 'suspended') {
      audioContext.resume().catch(() => {});
    }

    sharedAudioAnalyser = audioContext.createAnalyser();
    sharedAudioAnalyser.fftSize = 256;

    const bufferLength = sharedAudioAnalyser.frequencyBinCount;
    dataArray = new Uint8Array(bufferLength);

    analyser = sharedAudioAnalyser;

    isSharedAudioMode = true;
    isAudioInitialized = true;

    if (window.mirrorAudio) {
      connectMirrorAudioToAnalyser();
    }

    console.log('✅ 共享音频系统初始化完成, dataArray:', !!dataArray, 'sharedAudioAnalyser:', !!sharedAudioAnalyser);

    window.onMirrorAudioCreated = function() {
      console.log('🎵 镜像音频已创建，连接到分析器');
      connectMirrorAudioToAnalyser();
      if (window.visPlaylistState && window.visPlaylistState.isPlaying) {
        isMusicPlaying = true;
        evolutionPhase = 1;
      }
    };

    window.addEventListener('mirrorAudioCreated', function() {
      console.log('🎵 收到镜像音频创建事件');
      connectMirrorAudioToAnalyser();
      if (window.visPlaylistState && window.visPlaylistState.isPlaying) {
        isMusicPlaying = true;
        evolutionPhase = 1;
      }
    });

    // 注意：visPlaylistStateChanged 事件监听器已在 initScene 中设置

    setTimeout(() => {
      if (window.visPlaylistSync && window.visPlaylistSync.isConnected()) {
        console.log('📡 发送共享音频就绪信号');
        window.visPlaylistSync.broadcastControl('visAudioReady');
      }
    }, 500);

  } catch (error) {
    console.error('❌ 共享音频初始化失败:', error);
  }
}

// ===== 将镜像音频连接到分析器 =====
function connectMirrorAudioToAnalyser() {
  if (!audioContext || !sharedAudioAnalyser) return false;

  const mirrorAudio = window.mirrorAudio;
  if (!mirrorAudio) return false;

  // 如果 audioContext 被挂起，先恢复再连接
  if (audioContext.state === 'suspended') {
    console.log('audioContext 被挂起，等待恢复后再连接...');
    audioContext.resume().then(() => {
      console.log('audioContext 已恢复，现在连接镜像音频...');
      doConnectMirrorAudio(mirrorAudio);
    }).catch(err => {
      console.warn('audioContext 恢复失败:', err);
    });
    return false; // 返回 false 表示尚未完成连接
  }

  // audioContext 已经是 running 状态，直接连接
  return doConnectMirrorAudio(mirrorAudio);
}

// 实际执行连接的函数
function doConnectMirrorAudio(mirrorAudio) {
  try {
    // 检查是否已经连接过
    if (mirrorAudio._connectedToAnalyser) {
      console.log('镜像音频已经连接过');
      if (window.visPlaylistState && window.visPlaylistState.isPlaying) {
        isMusicPlaying = true;
        evolutionPhase = 1;
      }
      return true;
    }

    const source = audioContext.createMediaElementSource(mirrorAudio);
    source.connect(sharedAudioAnalyser);
    sharedAudioAnalyser.connect(audioContext.destination);
    mirrorAudio._connectedToAnalyser = true;
    console.log('✅ 镜像音频已连接到分析器');

    if (window.visPlaylistState && window.visPlaylistState.isPlaying) {
      isMusicPlaying = true;
      evolutionPhase = 1;
      console.log('🎵 动画状态已更新：播放中');
    }

    return true;
  } catch (err) {
    console.warn('连接镜像音频失败:', err.message);
    // 即使失败也尝试设置状态
    if (window.visPlaylistState && window.visPlaylistState.isPlaying) {
      isMusicPlaying = true;
      evolutionPhase = 1;
    }
    return true;
  }
}

// ===== 连接共享音频源 =====
function connectToSharedAudio() {
  if (!isSharedAudioMode || !audioContext || !sharedAudioAnalyser) {
    return false;
  }

  if (window.visPlaylistState && window.visPlaylistState.isPlaying !== undefined) {
    isMusicPlaying = window.visPlaylistState.isPlaying;
  }

  evolutionPhase = 1;
  return true;
}

// ===== 检查是否有共享音频可用 =====
function checkSharedAudio() {
  if (window.visPlaylistSync && window.visPlaylistSync.isConnected()) {
    const playlist = window.visPlaylistSync.getPlaylist();
    if (playlist && playlist.length > 0) {
      return true;
    }
  }
  return false;
}

// ===== 获取频谱数据（支持共享音频和本地音频）=====
function getFrequencyData() {
  if (isSharedAudioMode && sharedAudioAnalyser) {
    sharedAudioAnalyser.getByteFrequencyData(dataArray);
    return dataArray;
  } else if (analyser) {
    analyser.getByteFrequencyData(dataArray);
    return dataArray;
  }
  return null;
}

if (audioFile) {
  audioFile.addEventListener('change', (e) => {
    const file = e.target.files[0];
    if (file) {
      if (!isAudioInitialized) {
        initAudio();
      }
      const url = URL.createObjectURL(file);
      if (audio) {
        audio.src = url;
        audio.load();
        console.log('✅ 音乐已加载:', file.name);
        evolutionPhase = 1;
      }
    }
  });
}

if (playBtn) {
  playBtn.addEventListener('click', () => {
    if (!isAudioInitialized) {
      initAudio();
    }

    if (audio && audioContext) {
      if (audioContext.state === 'suspended') {
        audioContext.resume().then(() => {
          audio.play().then(() => {
            isMusicPlaying = true;
          }).catch(err => console.error('播放失败:', err));
        });
      } else {
        audio.play().then(() => {
          isMusicPlaying = true;
        }).catch(err => console.error('播放失败:', err));
      }
      evolutionPhase = 1;
    } else {
      alert('请先选择音乐文件');
    }
  });
}

if (pauseBtn) {
  pauseBtn.addEventListener('click', () => {
    if (audio) {
      audio.pause();
      isMusicPlaying = false;
    }
  });
}

// ===== 相机控制按钮 =====
cameraBtn.addEventListener('click', () => {
  isCameraControlEnabled = !isCameraControlEnabled;
  
  if (isCameraControlEnabled) {
    cameraBtn.textContent = '🎥 退出视角';
    cameraBtn.style.background = 'linear-gradient(135deg, #ff6b6b, #ee5a5a)';
    console.log('相机控制已启用');
  } else {
    cameraBtn.textContent = '🎥 自由视角';
    cameraBtn.style.background = 'linear-gradient(135deg, #00d4ff, #0099ff)';
    // 重置相机位置
    cameraAngleX = 0;
    cameraAngleY = 0;
    // 不需要调用 updateCameraPosition，因为相机会在 animate 中自动更新
    console.log('相机控制已禁用，视角已重置');
  }
});

// ===== 侧边栏控制 =====
const settingsBtn = document.getElementById('settingsBtn');
const sidebar = document.getElementById('sidebar');
const overlay = document.getElementById('overlay');

// 打开/关闭侧边栏
function toggleSidebar() {
  sidebar.classList.toggle('open');
  overlay.classList.toggle('active');
  settingsBtn.classList.toggle('active');
}

settingsBtn.addEventListener('click', toggleSidebar);
overlay.addEventListener('click', toggleSidebar);

// ===== 参数控制（实时生效）=====
// 粒子数量 - 实时调节星空密度
const particleCountSlider = document.getElementById('particleCount');
const particleCountValue = document.getElementById('particleCountValue');
particleCountSlider.addEventListener('input', (e) => {
  const value = parseInt(e.target.value);
  particleCountValue.textContent = value;
  config.particleCount = value;
  // 实时更新星空
  updateStarFieldDensity(value);
});

// 子粒子数量 - 实时调节尾迹密度
const subParticleCountSlider = document.getElementById('subParticleCount');
const subParticleCountValue = document.getElementById('subParticleCountValue');
subParticleCountSlider.addEventListener('input', (e) => {
  const value = parseInt(e.target.value);
  subParticleCountValue.textContent = value;
  config.subParticleCount = value;
  // 实时更新尾迹长度
  config.trailLength = Math.floor(value * 1.3);
});

// 最大速度 - 实时调节彗星最大速度
const maxSpeedSlider = document.getElementById('maxSpeed');
const maxSpeedValue = document.getElementById('maxSpeedValue');
maxSpeedSlider.addEventListener('input', (e) => {
  const value = parseFloat(e.target.value);
  maxSpeedValue.textContent = value.toFixed(1);
  config.maxSpeed = value;
});

// 初始速度 - 实时调节彗星基础速度
const initSpeedSlider = document.getElementById('initSpeed');
const initSpeedValue = document.getElementById('initSpeedValue');
initSpeedSlider.addEventListener('input', (e) => {
  const value = parseFloat(e.target.value);
  initSpeedValue.textContent = value.toFixed(1);
  config.initSpeed = value;
  config.cometSpeed = value;
});

// 主题颜色 - 实时改变主题色
const themeColorPicker = document.getElementById('themeColor');
themeColorPicker.addEventListener('input', (e) => {
  const color = e.target.value;
  config.themeColor = color;
  document.documentElement.style.setProperty('--theme-color', color);
  // 实时更新脉冲环颜色
  updatePulseRingColor(color);
});

// 触发值 - 实时调节音频敏感度
const triggerSlider = document.getElementById('triggerThreshold');
const triggerValue = document.getElementById('triggerValue');
triggerSlider.addEventListener('input', (e) => {
  const value = parseInt(e.target.value);
  triggerValue.textContent = value;
  config.triggerThreshold = value;
});

// ===== 脉冲环高级设置 =====
// 脉冲环密度 - 控制粒子数量
const ringDensitySlider = document.getElementById('ringDensity');
const ringDensityValue = document.getElementById('ringDensityValue');
ringDensitySlider.addEventListener('input', (e) => {
  const value = parseInt(e.target.value);
  ringDensityValue.textContent = value;
  config.ringDensity = value;
});

// 脉冲环强度 - 控制粒子大小和亮度
const ringIntensitySlider = document.getElementById('ringIntensity');
const ringIntensityValue = document.getElementById('ringIntensityValue');
ringIntensitySlider.addEventListener('input', (e) => {
  const value = parseFloat(e.target.value);
  ringIntensityValue.textContent = value.toFixed(1);
  config.ringIntensity = value;
});

// 脉冲环紧凑度 - 控制环的半径范围
const ringCompactnessSlider = document.getElementById('ringCompactness');
const ringCompactnessValue = document.getElementById('ringCompactnessValue');
ringCompactnessSlider.addEventListener('input', (e) => {
  const value = parseFloat(e.target.value);
  ringCompactnessValue.textContent = value.toFixed(1);
  config.ringCompactness = value;
});

// 音乐对比度 - 控制音频强度差异
const musicContrastSlider = document.getElementById('musicContrast');
const musicContrastValue = document.getElementById('musicContrastValue');
musicContrastSlider.addEventListener('input', (e) => {
  const value = parseFloat(e.target.value);
  musicContrastValue.textContent = value.toFixed(1);
  config.musicContrast = value;
});

// ===== 背景图片上传 =====
const bgImageUpload = document.getElementById('bgImageUpload');
const bgOpacitySlider = document.getElementById('bgOpacity');
const bgOpacityValue = document.getElementById('bgOpacityValue');
const removeBgBtn = document.getElementById('removeBgBtn');

// 上传背景图片
bgImageUpload.addEventListener('change', (e) => {
  const file = e.target.files[0];
  if (!file) return;
  
  const reader = new FileReader();
  reader.onload = (event) => {
    const img = new Image();
    img.onload = () => {
      // 创建纹理
      bgImageTexture = new THREE.Texture(img);
      bgImageTexture.needsUpdate = true;
      
      // 应用到场景背景
      applyBackgroundImage();
      console.log('背景图片已加载:', file.name);
    };
    img.src = event.target.result;
  };
  reader.readAsDataURL(file);
});

// 应用背景图片
function applyBackgroundImage() {
  if (!scene || !bgImageTexture) return;
  
  // 保存当前背景颜色
  if (!(scene.background instanceof THREE.Texture)) {
    originalBgColor = scene.background instanceof THREE.Color ? scene.background.getHex() : 0x000814;
  }
  
  // 创建混合纹理（图片 + 颜色）
  const canvas = document.createElement('canvas');
  canvas.width = window.innerWidth;
  canvas.height = window.innerHeight;
  const ctx = canvas.getContext('2d');
  
  // 绘制图片
  const img = bgImageTexture.image;
  // 计算填充方式（cover/contain）
  const imgAspect = img.width / img.height;
  const canvasAspect = canvas.width / canvas.height;
  let drawWidth, drawHeight, offsetX, offsetY;
  
  if (imgAspect > canvasAspect) {
    drawHeight = canvas.height;
    drawWidth = img.width * (canvas.height / img.height);
    offsetX = (canvas.width - drawWidth) / 2;
    offsetY = 0;
  } else {
    drawWidth = canvas.width;
    drawHeight = img.height * (canvas.width / img.width);
    offsetX = 0;
    offsetY = (canvas.height - drawHeight) / 2;
  }
  
  ctx.drawImage(img, offsetX, offsetY, drawWidth, drawHeight);
  
  // 应用透明度
  ctx.fillStyle = `rgba(0, 0, 0, ${1 - config.bgOpacity})`;
  ctx.fillRect(0, 0, canvas.width, canvas.height);
  
  // 创建新的纹理
  const bgTexture = new THREE.CanvasTexture(canvas);
  bgTexture.needsUpdate = true;
  
  scene.background = bgTexture;
}

// 背景透明度调节
bgOpacitySlider.addEventListener('input', (e) => {
  const value = parseFloat(e.target.value);
  bgOpacityValue.textContent = value.toFixed(2);
  config.bgOpacity = value;
  
  // 如果有背景图片，重新应用
  if (bgImageTexture) {
    applyBackgroundImage();
  }
});

// 移除背景图片
removeBgBtn.addEventListener('click', () => {
  bgImageTexture = null;
  // 恢复当前皮肤的背景
  applySkin(currentSkinId);
  bgImageUpload.value = ''; // 清空文件输入
  console.log('背景图片已移除');
});

// ===== WASD键盘控制设置 =====
const controlSensitivitySlider = document.getElementById('controlSensitivity');
const controlSensitivityValue = document.getElementById('controlSensitivityValue');
const boostMultiplierSlider = document.getElementById('boostMultiplier');
const boostMultiplierValue = document.getElementById('boostMultiplierValue');
const accelerationSlider = document.getElementById('acceleration');
const accelerationValue = document.getElementById('accelerationValue');
const frictionSlider = document.getElementById('friction');
const frictionValue = document.getElementById('frictionValue');
const wasdToggleBtn = document.getElementById('wasdToggleBtn');

wasdToggleBtn.addEventListener('click', () => {
  isWASDControlEnabled = !isWASDControlEnabled;
  if (isWASDControlEnabled) {
    wasdToggleBtn.textContent = '禁用 WASD 控制';
    wasdToggleBtn.style.background = 'rgba(100, 200, 255, 0.3)';
    wasdToggleBtn.style.color = '#00d4ff';
    wasdToggleBtn.style.borderColor = '#00d4ff';
  } else {
    wasdToggleBtn.textContent = '启用 WASD 控制';
    wasdToggleBtn.style.background = 'rgba(100, 200, 255, 0.1)';
    wasdToggleBtn.style.color = 'rgba(100, 200, 255, 0.7)';
    wasdToggleBtn.style.borderColor = 'rgba(100, 200, 255, 0.5)';
    // 重置速度
    userVelocity.set(0, 0, 0);
  }
});

controlSensitivitySlider.addEventListener('input', (e) => {
  const value = parseFloat(e.target.value);
  controlSensitivityValue.textContent = value.toFixed(1);
  config.controlSensitivity = value;
});

boostMultiplierSlider.addEventListener('input', (e) => {
  const value = parseFloat(e.target.value);
  boostMultiplierValue.textContent = value.toFixed(1);
  config.boostMultiplier = value;
});

accelerationSlider.addEventListener('input', (e) => {
  const value = parseFloat(e.target.value);
  accelerationValue.textContent = value.toFixed(2);
  config.acceleration = value;
});

frictionSlider.addEventListener('input', (e) => {
  const value = parseFloat(e.target.value);
  frictionValue.textContent = value.toFixed(2);
  config.friction = value;
});

// 皮肤选择
const skinOptions = document.querySelectorAll('.skin-option');
skinOptions.forEach(option => {
  option.addEventListener('click', () => {
    // 移除所有active类
    skinOptions.forEach(s => s.classList.remove('active'));
    // 添加active类到当前选项
    option.classList.add('active');
    const skinId = option.dataset.skin;
    currentSkinId = skinId; // 保存当前皮肤ID
    console.log('选择皮肤:', skinId);
    applySkin(skinId);
  });
});

// 应用皮肤
function applySkin(skinId) {
  const skins = {
    '1': { bg: 'linear-gradient(135deg, #0a0e27 0%, #1a0a3e 100%)', fog: 0x000814 },
    '2': { bg: 'linear-gradient(135deg, #1a0a3e 0%, #0a0e27 100%)', fog: 0x1a0a3e },
    '3': { bg: 'linear-gradient(135deg, #2a0a1e 0%, #1a0a3e 100%)', fog: 0x2a0a1e },
    '4': { bg: 'linear-gradient(135deg, #0a1a2e 0%, #0a0e27 100%)', fog: 0x0a1a2e },
    '5': { bg: 'linear-gradient(135deg, #1e1a0a 0%, #2a0a1e 100%)', fog: 0x1e1a0a }
  };

  const skin = skins[skinId];
  if (skin) {
    document.body.style.background = skin.bg;
    if (scene) {
      scene.background = new THREE.Color(skin.fog);
      if (scene.fog) {
        scene.fog.color = new THREE.Color(skin.fog);
      } else {
        scene.fog = new THREE.Fog(skin.fog, 800, 1500);
      }
    }
    console.log('应用皮肤:', skinId, skin);
  }
}

// 曝光 - 实时调节场景亮度
const exposureSlider = document.getElementById('exposure');
const exposureValue = document.getElementById('exposureValue');
exposureSlider.addEventListener('input', (e) => {
  const value = parseFloat(e.target.value);
  exposureValue.textContent = value.toFixed(1);
  config.exposure = value;
  // 实时更新渲染器曝光
  if (renderer) {
    renderer.toneMappingExposure = value;
  }
  // 更新后期处理效果
  updatePostProcessingEffects();
});

// 对比度 - 实时调节视觉效果强度
const contrastSlider = document.getElementById('contrast');
const contrastValue = document.getElementById('contrastValue');
contrastSlider.addEventListener('input', (e) => {
  const value = parseFloat(e.target.value);
  contrastValue.textContent = value.toFixed(1);
  config.contrast = value;
  // 实时更新脉冲环和尾迹的可见度
  updateVisualContrast(value);
});

// ===== 实时更新函数 =====
// 更新星空密度
function updateStarFieldDensity(count) {
  // 调整星空可见性
  starFieldLayers.forEach((layer, index) => {
    const ratio = count / 3000; // 基于默认3000的比例
    layer.mesh.material.opacity = Math.min(0.7, layer.mesh.material.opacity * ratio);
  });
}

// 更新脉冲环颜色
function updatePulseRingColor(colorHex) {
  const color = new THREE.Color(colorHex);
  // 更新现有脉冲环颜色
  pulseRings.forEach(ring => {
    if (ring.mesh && ring.mesh.material) {
      ring.mesh.material.color = color;
    }
  });
}

// 更新后期处理效果
function updatePostProcessingEffects() {
  // 调整bloom效果强度
  if (composer && composer.passes) {
    composer.passes.forEach(pass => {
      // 检查是否是UnrealBloomPass（通过构造函数名称）
      if (pass.constructor && pass.constructor.name === 'UnrealBloomPass') {
        pass.strength = 0.5 * config.exposure;
        pass.radius = 0.4 * config.exposure;
      }
    });
  }
  // 同时调整屏幕合成器的bloom
  if (composerScreen && composerScreen.passes) {
    composerScreen.passes.forEach(pass => {
      if (pass.constructor && pass.constructor.name === 'UnrealBloomPass') {
        pass.strength = 0.5 * config.exposure;
        pass.radius = 0.4 * config.exposure;
      }
    });
  }
}

// 更新视觉对比度
function updateVisualContrast(value) {
  // 调整尾迹线透明度
  if (trailLineMesh && trailLineMesh.material) {
    trailLineMesh.material.opacity = Math.min(1, 0.8 * value);
  }
  
  // 调整脉冲环可见度 - 修改uniforms中的透明度
  pulseRings.forEach(ring => {
    if (ring.mesh && ring.mesh.material && ring.mesh.material.uniforms) {
      // 对于ShaderMaterial，需要调整uniforms
      const material = ring.mesh.material;
      if (material.uniforms.opacity !== undefined) {
        material.uniforms.opacity.value = Math.min(1, 0.5 * value);
      }
    }
  });
  
  // 调整星空亮度
  starFieldLayers.forEach((layer, index) => {
    const baseOpacity = [0.3, 0.5, 0.7][index] || 0.5;
    layer.mesh.material.opacity = Math.min(1, baseOpacity * value);
  });
}

// ===== 彗星尾迹更新 =====
function updateCometTrail(deltaTime) {
  const comet = cometParticles[0];
  if (!comet || !comet.active) return;

  // 初始化方向变量
  if (!comet.initialized) {
    comet.initialized = true;
    comet.currentDirection = { x: 1, y: 0, z: 0 };
    comet.turnSpeed = 0.008;
    comet.targetDirection = { x: 1, y: 0, z: 0 };
    comet.autoTimer = 0;
    comet.autoInterval = 1 + Math.random() * 2;
  }

  // ===== WASD用户控制逻辑 =====
  const boostMultiplier = keys.shift ? config.boostMultiplier : 1.0;

  if (isWASDControlEnabled) {
    // 计算相机的前、右向量
    const cameraForward = new THREE.Vector3();
    camera.getWorldDirection(cameraForward);
    const cameraRight = new THREE.Vector3().crossVectors(cameraForward, camera.up).normalize();

    // 根据WASD输入计算方向
    const inputDir = new THREE.Vector3(0, 0, 0);
    if (keys.w) inputDir.add(cameraForward);
    if (keys.s) inputDir.sub(cameraForward);
    if (keys.a) inputDir.sub(cameraRight);
    if (keys.d) inputDir.add(cameraRight);

    isUserControlling = keys.w || keys.a || keys.s || keys.d;

    if (isUserControlling && inputDir.length() > 0) {
      inputDir.normalize().multiplyScalar(config.cometSpeed * config.controlSensitivity * boostMultiplier);
    }

    userVelocity.lerp(inputDir, config.acceleration * 3);
    userVelocity.multiplyScalar(config.friction);

    if (isUserControlling) {
      comet.currentDirection.x = userVelocity.x * 0.3 + comet.currentDirection.x * 0.7;
      comet.currentDirection.y = userVelocity.y * 0.3 + comet.currentDirection.y * 0.7;
      comet.currentDirection.z = userVelocity.z * 0.3 + comet.currentDirection.z * 0.7;

      const len = Math.sqrt(
        comet.currentDirection.x ** 2 +
        comet.currentDirection.y ** 2 +
        comet.currentDirection.z ** 2
      );
      if (len > 0) {
        comet.currentDirection.x /= len;
        comet.currentDirection.y /= len;
        comet.currentDirection.z /= len;
      }
    }
  } else {
    // ===== 自动转向逻辑 =====
    isUserControlling = false;
    userVelocity.set(0, 0, 0);

    comet.autoTimer += deltaTime;

    // 定时器触发时生成新目标方向
    if (comet.autoTimer >= comet.autoInterval) {
      comet.autoTimer = 0;
      comet.autoInterval = 1 + Math.random() * 2;
      const angle = Math.random() * Math.PI * 2;
      const elevation = (Math.random() - 0.5) * Math.PI * 0.5;
      comet.targetDirection = {
        x: Math.cos(angle) * Math.cos(elevation),
        y: Math.sin(elevation),
        z: Math.sin(angle) * Math.cos(elevation)
      };
    }

    // 平滑转向目标方向
    comet.currentDirection.x += (comet.targetDirection.x - comet.currentDirection.x) * comet.turnSpeed;
    comet.currentDirection.y += (comet.targetDirection.y - comet.currentDirection.y) * comet.turnSpeed;
    comet.currentDirection.z += (comet.targetDirection.z - comet.currentDirection.z) * comet.turnSpeed;

    const len = Math.sqrt(
      comet.currentDirection.x ** 2 +
      comet.currentDirection.y ** 2 +
      comet.currentDirection.z ** 2
    );
    if (len > 0) {
      comet.currentDirection.x /= len;
      comet.currentDirection.y /= len;
      comet.currentDirection.z /= len;
    }
  }

  // 根据当前方向移动彗星 - 使用配置的速度
  const speed = (config.cometSpeed || 2.0) * boostMultiplier; // 基础速度（可配置）
  comet.mesh.position.x += comet.currentDirection.x * speed;
  comet.mesh.position.y += comet.currentDirection.y * speed;
  comet.mesh.position.z += comet.currentDirection.z * speed;
  
  // 让彗星朝向运动方向
  // 圆锥默认是Y轴朝上，需要让它指向运动方向
  const targetPos = new THREE.Vector3(
    comet.mesh.position.x + comet.currentDirection.x * 10,
    comet.mesh.position.y + comet.currentDirection.y * 10,
    comet.mesh.position.z + comet.currentDirection.z * 10
  );

  // 使用lookAt让圆锥指向目标，然后调整旋转使尖端朝前
  comet.mesh.lookAt(targetPos);
  // 圆锥的尖端默认在Y轴正方向，lookAt会让Y轴指向目标，这正是我们想要的
  // 但需要再旋转90度让圆锥的尖端朝前而不是侧面
  comet.mesh.rotateX(Math.PI / 2);

  // ===== 加速时的视觉效果 =====
  if (boostMultiplier > 1) {
    // 加速时彗星稍微拉长（缩放）
    comet.mesh.scale.set(1, 1 + (boostMultiplier - 1) * 0.3, 1);
    // 增加彗星光晕亮度
    if (cometParticles[0] && cometParticles[0].glow) {
      cometParticles[0].glow.material.opacity = Math.min(0.3, 0.15 * boostMultiplier);
    }
  } else {
    comet.mesh.scale.set(1, 1, 1);
    if (cometParticles[0] && cometParticles[0].glow) {
      cometParticles[0].glow.material.opacity = 0.15;
    }
  }

  // 记录彗星位置到历史轨迹
  cometTrailHistory.push({
    x: comet.mesh.position.x,
    y: comet.mesh.position.y,
    z: comet.mesh.position.z,
    time: Date.now(),
    boost: boostMultiplier > 1 // 记录是否在加速
  });

  // 限制历史记录长度（加速时可以记录更多）
  const maxHistory = boostMultiplier > 1 ? MAX_TRAIL_HISTORY * 1.5 : MAX_TRAIL_HISTORY;
  while (cometTrailHistory.length > maxHistory) {
    cometTrailHistory.shift();
  }

  // 更新连贯的尾迹线条
  const trailLine = trailParticles.find(t => t.type === 'line');
  if (trailLine && cometTrailHistory.length >= 2) {
    const positions = trailLine.mesh.geometry.attributes.position.array;
    // 加速时尾迹更长
    const baseTrailLength = 100;
    const trailLength = boostMultiplier > 1
      ? Math.min(cometTrailHistory.length, baseTrailLength * 1.5)
      : Math.min(cometTrailHistory.length, baseTrailLength);

    // 获取最近的历史位置作为尾迹
    for (let i = 0; i < trailLength; i++) {
      const idx = cometTrailHistory.length - 1 - i;
      if (idx >= 0) {
        const point = cometTrailHistory[idx];
        positions[i * 3] = point.x;
        positions[i * 3 + 1] = point.y;
        positions[i * 3 + 2] = point.z;
      }
    }

    trailLine.mesh.geometry.attributes.position.needsUpdate = true;
    trailLine.mesh.geometry.setDrawRange(0, trailLength);

    // 加速时尾迹更亮
    const baseColor = new THREE.Color(config.themeColor);
    if (boostMultiplier > 1) {
      // 加速时颜色更亮，偏向白色
      const boostedColor = baseColor.clone().lerp(new THREE.Color(0xffffff), (boostMultiplier - 1) * 0.3);
      trailLine.mesh.material.color = boostedColor;
      trailLine.mesh.material.opacity = Math.min(0.9, 0.5 * boostMultiplier);
    } else {
      trailLine.mesh.material.color = baseColor;
      trailLine.mesh.material.opacity = 0.5;
    }
  }

  // 更新轨迹线
  updateTrailLine();
}

// ===== 爆炸粒子系统更新 =====
function updateVortexSystem(deltaTime) {
  const comet = cometParticles[0];
  if (!comet) return;

  // 更新向外扩散的粒子
  explosionParticles.forEach((particle, i) => {
    // 粒子跟随彗星位置作为基准
    particle.basePosition = {
      x: comet.mesh.position.x,
      y: comet.mesh.position.y,
      z: comet.mesh.position.z
    };

    // 如果粒子不活跃，重置到彗星位置
    if (!particle.active) {
      particle.mesh.position.x = particle.basePosition.x;
      particle.mesh.position.y = particle.basePosition.y;
      particle.mesh.position.z = particle.basePosition.z;
      particle.distance = 0;
    }

    // 粒子向外移动
    if (particle.active) {
      particle.mesh.position.x += particle.velocity.x;
      particle.mesh.position.y += particle.velocity.y;
      particle.mesh.position.z += particle.velocity.z;

      // 计算距离
      const dx = particle.mesh.position.x - particle.basePosition.x;
      const dy = particle.mesh.position.y - particle.basePosition.y;
      const dz = particle.mesh.position.z - particle.basePosition.z;
      particle.distance = Math.sqrt(dx * dx + dy * dy + dz * dz);

      // 如果超出最大距离，重置
      if (particle.distance > particle.maxDistance) {
        particle.active = false;
        particle.mesh.position.x = particle.basePosition.x;
        particle.mesh.position.y = particle.basePosition.y;
        particle.mesh.position.z = particle.basePosition.z;
        particle.distance = 0;
        particle.mesh.material.opacity = 0;
      }
    }
  });

  // 相位管理：进化阶段 - 音乐律动驱动
  if (evolutionPhase >= 1 && dataArray) {
    // 获取音频数据
    const lowFreq = dataArray[0] / 255;      // 低频 - 节奏
    const midFreq = dataArray[16] / 255;     // 中频
    const highFreq = dataArray[32] / 255;    // 高频
    const avgFreq = dataArray.reduce((a, b) => a + b, 0) / dataArray.length / 255; // 平均强度

    // 彗星始终保持活跃和可见
    cometParticles.forEach(c => {
      c.active = true;
      c.mesh.visible = true;
    });
    trailParticles.forEach(t => {
      t.active = true;
      t.mesh.visible = true;
    });

    // 频谱条随音乐律动显现
    spectrumBars.forEach((bar, i) => {
      const barFreq = dataArray[i % 64] / 255;
      const barThreshold = 0.15;
      if (barFreq > barThreshold) {
        bar.mesh.visible = true;
        const targetOp = Math.min(bar.targetOpacity, (barFreq - barThreshold) * 1.5);
        bar.mesh.material.opacity += (targetOp - bar.mesh.material.opacity) * 0.15;
        // 高度随音乐变化
        bar.mesh.scale.y = 1 + barFreq * bar.maxHeight;
        bar.mesh.position.y = bar.mesh.scale.y / 2;
      } else {
        bar.mesh.material.opacity *= 0.9;
        if (bar.mesh.material.opacity < 0.01) bar.mesh.visible = false;
      }
    });
  }
  
  // ===== 脉冲环系统（根据音乐从彗星中心爆发）=====
  const cometForRings = cometParticles[0];

  // 计算音频强度（使用低频部分更敏感地反应节奏）
  let audioIntensity = 0.1;
  if (dataArray) {
    // 使用低频和中频的加权平均，更敏感地反应节奏
    const lowFreq = dataArray[0] / 255;  // 低频 - 节奏
    const midFreq = dataArray[8] / 255;  // 中低频
    const avgFreq = dataArray.reduce((a, b) => a + b, 0) / dataArray.length / 255;
    // 加权：低频 50%，中低频 30%，平均 20%
    audioIntensity = lowFreq * 0.5 + midFreq * 0.3 + avgFreq * 0.2;
    // 应用音乐对比度 - 增强差异效果
    const contrast = config.musicContrast || 1.0;
    audioIntensity = Math.pow(audioIntensity, 1 / contrast); // 对比度 > 1 时增强差异
    audioIntensity = Math.max(0.05, audioIntensity);
  }

  // 只在音乐播放且有彗星时创建新的脉冲环
  // 根据音乐节奏创建脉冲环
  if (cometForRings && isMusicPlaying && cometTrailHistory.length > 0) {
    // 应用脉冲环密度控制检测频率
    const density = config.ringDensity || 50;
    const checkInterval = Math.max(1, Math.floor(100 / density)); // 密度越高，检测越频繁
    if (Math.floor(time * 60) % checkInterval === 0) {
      const latestPos = cometTrailHistory[cometTrailHistory.length - 1];
      // 使用配置的触发阈值（将0-255映射到0-1）
      const threshold = config.triggerThreshold / 255 * 0.3; // 最大阈值约0.3
      if (audioIntensity > threshold) {
        // 应用脉冲环强度到audioIntensity
        const intensity = config.ringIntensity || 1.0;
        const adjustedIntensity = Math.min(1.0, audioIntensity * intensity);
        const ring = createPulseRing(
          new THREE.Vector3(latestPos.x, latestPos.y, latestPos.z),
          adjustedIntensity
        );
        pulseRings.push(ring);

        // 同时创建3D音符粒子（沿着脉冲环轨迹分布）
        if (audioIntensity > 0.2) {
          // 应用脉冲环紧凑度和强度到半径计算
          const compactness = config.ringCompactness || 1.0;
          // 计算最终半径（与脉冲环相同，但受紧凑度影响）
          let finalRadius;
          if (audioIntensity < 0.3) {
            finalRadius = (3.0 + audioIntensity / 0.3 * 12.0) * compactness;
          } else if (audioIntensity < 0.6) {
            finalRadius = (15.0 + (audioIntensity - 0.3) / 0.3 * 35.0) * compactness;
          } else {
            finalRadius = (50.0 + (audioIntensity - 0.6) / 0.4 * 130.0) * compactness;
          }

          // 在环上均匀分布多个音符 - 减少数量以提高性能
          const noteCount = Math.floor(2 + audioIntensity * 4); // 2-6个音符
          for (let i = 0; i < noteCount; i++) {
            const angle = (i / noteCount) * Math.PI * 2; // 均匀分布在环上
            const noteParticle = createMusicNoteParticle(
              new THREE.Vector3(latestPos.x, latestPos.y, latestPos.z),
              audioIntensity,
              angle,
              finalRadius
            );
            if (noteParticle) {
              musicNoteParticles.push(noteParticle);
            }
          }
        }
      }
    }
  }
  
  // 更新所有脉冲环
  updatePulseRings(deltaTime);
  
  // 更新音符粒子
  updateMusicNoteParticles();
}

// ===== 动画循环 =====
function animate() {
  requestAnimationFrame(animate);
  const deltaTime = 0.016;
  time += 0.016;

  // 获取音频数据
  if (isSharedAudioMode && sharedAudioAnalyser && dataArray) {
    sharedAudioAnalyser.getByteFrequencyData(dataArray);
  } else if (analyser && dataArray) {
    analyser.getByteFrequencyData(dataArray);
  }





  // 更新彗星尾迹
  updateCometTrail(deltaTime);

  // 更新漩涡系统
  updateVortexSystem(deltaTime);

  // 更新星球系统（动态生成和清理）
  updatePlanets();

  // 更新星空背景
  updateStarField();

  // 相机系统：始终跟随彗星，鼠标控制视角偏移
  const comet = cometParticles[0];
  if (comet && comet.active) {
    // 基础运镜参数
    const orbitSpeed = 0.05;
    const radius = 90;
    const heightAmp = 35;

    // 计算基础相机位置（自动运镜）
    const angle = time * orbitSpeed;
    const heightAngle = time * orbitSpeed * 0.5;
    
    // 基础位置：以彗星为中心做环绕
    const baseX = comet.mesh.position.x + Math.cos(angle) * radius;
    const baseZ = comet.mesh.position.z + Math.sin(angle) * radius;
    const baseY = comet.mesh.position.y + Math.sin(heightAngle) * heightAmp + 20;

    if (isCameraControlEnabled) {
      // 自由视角模式：在基础位置上应用鼠标控制的偏移
      // 使用球坐标计算偏移
      const offsetX = cameraRadius * Math.sin(cameraAngleX) * Math.cos(cameraAngleY);
      const offsetY = cameraRadius * Math.sin(cameraAngleY);
      const offsetZ = cameraRadius * Math.cos(cameraAngleX) * Math.cos(cameraAngleY);
      
      camera.position.x = baseX + offsetX;
      camera.position.y = baseY + offsetY;
      camera.position.z = baseZ + offsetZ;
      
      // 看向彗星
      camera.lookAt(comet.mesh.position);
    } else {
      // 自动运镜模式
      camera.position.x = baseX;
      camera.position.y = baseY;
      camera.position.z = baseZ;
      camera.lookAt(comet.mesh.position);
    }
  }

  particles.forEach((particle) => {
    const positions = particle.mesh.geometry.attributes.position.array;
    for (let i = 0; i < positions.length; i += 3) {
      positions[i] += particle.velocities[i / 3].x;
      positions[i + 1] += particle.velocities[i / 3].y;
      positions[i + 2] += particle.velocities[i / 3].z;

      if (positions[i] > 400) positions[i] = -400;
      if (positions[i] < -400) positions[i] = 400;
      if (positions[i + 1] > 400) positions[i + 1] = -400;
      if (positions[i + 1] < -400) positions[i + 1] = 400;
    }
    particle.mesh.geometry.attributes.position.needsUpdate = true;
  });

  const comp = initScene._composite;
  if (comp && tempRenderTarget && accumRenderTargets[0]) {
    // 直接渲染到屏幕，不使用尾迹累积
    renderer.setRenderTarget(null);
    renderer.clear();
    renderer.render(scene, camera);
  } else {
    renderer.setRenderTarget(null);
    renderer.clear();
    renderer.render(scene, camera);
  }
  
  // 在顶层渲染音符专用层（确保音符在最上层显示）
  if (musicNoteLayer && musicNoteParticles.length > 0) {
    renderer.autoClear = false;
    renderer.render(musicNoteLayer, camera);
    renderer.autoClear = true;
  }
}

// ===== 窗口响应式 =====
function onWindowResize() {
  camera.aspect = window.innerWidth / window.innerHeight;
  camera.updateProjectionMatrix();
  renderer.setSize(window.innerWidth, window.innerHeight);
  if (tempRenderTarget) tempRenderTarget.setSize(window.innerWidth, window.innerHeight);
  if (accumRenderTargets[0]) accumRenderTargets[0].setSize(window.innerWidth, window.innerHeight);
  if (accumRenderTargets[1]) accumRenderTargets[1].setSize(window.innerWidth, window.innerHeight);
  if (composerScreen && composerScreen.setSize) composerScreen.setSize(window.innerWidth, window.innerHeight);
}

// ===== 启动 =====
initScene();
animate();
console.log('✅ 星星音乐 - 宇宙漩涡可视化已就绪，请选择音乐文件开始');