// ===== GPU 加速粒子系统 - 自定义 Shader =====

// 顶点着色器 - 锥形喷射（彗星尾迹）
const coneVertexShader = `
  uniform float time;
  uniform vec3 centerPos;
  uniform float audioIntensity;
  uniform float audioLowFreq;
  uniform float audioMidFreq;
  uniform float emitDirection;
  
  attribute float size;
  attribute vec3 customColor;
  attribute float angle;
  attribute float radius;
  attribute float speed;
  
  varying vec3 vColor;
  varying float vAlpha;
  
  void main() {
    vColor = customColor;
    
    // 锥形扩散计算 - 沿负 X 轴方向喷射（彗星尾部）
    float coneAngle = 0.3 + audioLowFreq * 0.2;
    float maxRadius = 60.0 + audioIntensity * 80.0;
    
    float normalizedRadius = radius / 100.0;
    float currentRadius = normalizedRadius * maxRadius;
    float spreadAngle = angle * (0.5 + normalizedRadius);
    
    float x = -currentRadius;
    float y = cos(spreadAngle) * currentRadius * coneAngle * normalizedRadius;
    float z = sin(spreadAngle) * currentRadius * coneAngle * normalizedRadius;
    
    float pulse = sin(time * speed * 2.0 + angle * 6.0) * audioIntensity * currentRadius * 0.2;
    float breath = sin(time * 1.5) * 0.15 + 0.85;
    
    vec3 pos = centerPos + vec3(x * breath, y * breath, z + pulse);
    float newSize = size * (1.0 + audioIntensity * 1.5) * breath;
    
    vec4 mvPosition = modelViewMatrix * vec4(pos, 1.0);
    gl_Position = projectionMatrix * mvPosition;
    gl_PointSize = newSize * (300.0 / -mvPosition.z);
    vAlpha = (0.4 + audioIntensity * 0.4) * (1.0 - normalizedRadius * 0.4);
  }
`;

// 顶点着色器 - 扩散环（固定位置，半径向外扩散）
const ringVertexShader = `
  uniform float time;
  uniform vec3 centerPos;
  uniform float audioIntensity;
  uniform float audioLowFreq;
  uniform float audioMidFreq;
  uniform float emitDirection;
  uniform float ringAge; // 环的年龄（秒）
  
  attribute float size;
  attribute vec3 customColor;
  attribute float angle; // 0-2PI，粒子在环上的角度
  attribute float radius; // 0-100，粒子在环宽度上的位置
  attribute float speed;
  
  varying vec3 vColor;
  varying float vAlpha;
  
  void main() {
    vColor = customColor;
    
    // 环的半径参数
    float baseRadius = 30.0 + audioIntensity * 50.0;
    
    // 扩散进度：随时间从 0 增加到 1（约2秒完成扩散）
    float expandProgress = min(ringAge * 0.5, 1.0);
    
    // 当前环的实际半径（从中心向外扩散）
    float currentRingRadius = baseRadius * expandProgress;
    
    // 环的宽度
    float ringWidth = 10.0 + audioLowFreq * 15.0;
    
    // 粒子在环宽度上的偏移
    float widthOffset = (radius / 100.0) * ringWidth;
    
    // 最终半径 = 环半径 + 宽度偏移
    float finalRadius = currentRingRadius + widthOffset - ringWidth * 0.5;
    
    // 计算环上位置（YZ 平面上的圆环，垂直于彗星运动方向）
    float y = cos(angle) * finalRadius;
    float z = sin(angle) * finalRadius;
    float x = 0.0; // 固定在历史位置
    
    // 最终位置 = 固定中心 + 环位置
    vec3 pos = centerPos + vec3(x, y, z);
    
    // 粒子大小
    float newSize = size * (1.0 + audioIntensity * 1.5);
    
    vec4 mvPosition = modelViewMatrix * vec4(pos, 1.0);
    gl_Position = projectionMatrix * mvPosition;
    gl_PointSize = newSize * (300.0 / -mvPosition.z);
    
    // 透明度 - 环中心亮，边缘暗，不随时间淡出
    float distFromCenter = abs(widthOffset - ringWidth * 0.5) / (ringWidth * 0.5);
    vAlpha = (1.0 - distFromCenter) * (0.4 + audioIntensity * 0.4);
  }
`;

// 片段着色器（共用）
const particleFragmentShader = `
  uniform sampler2D pointTexture;
  
  varying vec3 vColor;
  varying float vAlpha;
  
  void main() {
    vec2 coord = gl_PointCoord - vec2(0.5);
    float dist = length(coord);
    
    if (dist > 0.5) discard;
    
    float alpha = (0.5 - dist) * 2.0 * vAlpha;
    alpha = pow(alpha, 0.8);
    
    gl_FragColor = vec4(vColor, alpha);
  }
`;

// GPU 粒子系统类
class GPUParticleSystem {
  constructor(scene, maxParticles = 50000, mode = 'cone') {
    this.scene = scene;
    this.maxParticles = maxParticles;
    this.mode = mode; // 'cone' 或 'ring'
    this.particles = null;
    this.uniforms = null;
    this.attributes = null;
    this.systemPosition = new THREE.Vector3(0, 0, 0); // 粒子系统位置
    this.ringAge = 0; // 扩散环的年龄
    this.birthTime = Date.now();
  }
  
  init() {
    const geometry = new THREE.BufferGeometry();
    
    const positions = new Float32Array(this.maxParticles * 3);
    const colors = new Float32Array(this.maxParticles * 3);
    const sizes = new Float32Array(this.maxParticles);
    const angles = new Float32Array(this.maxParticles);
    const radii = new Float32Array(this.maxParticles);
    const speeds = new Float32Array(this.maxParticles);
    
    for (let i = 0; i < this.maxParticles; i++) {
      positions[i * 3] = 0;
      positions[i * 3 + 1] = 0;
      positions[i * 3 + 2] = 0;
      
      colors[i * 3] = 0.0;
      colors[i * 3 + 1] = 0.8;
      colors[i * 3 + 2] = 1.0;
      
      sizes[i] = 1.0 + Math.random() * 2.0;
      angles[i] = Math.random() * Math.PI * 2;
      radii[i] = Math.random() * 100;
      speeds[i] = 0.5 + Math.random() * 1.5;
    }
    
    geometry.setAttribute('position', new THREE.BufferAttribute(positions, 3));
    geometry.setAttribute('customColor', new THREE.BufferAttribute(colors, 3));
    geometry.setAttribute('size', new THREE.BufferAttribute(sizes, 1));
    geometry.setAttribute('angle', new THREE.BufferAttribute(angles, 1));
    geometry.setAttribute('radius', new THREE.BufferAttribute(radii, 1));
    geometry.setAttribute('speed', new THREE.BufferAttribute(speeds, 1));
    
    this.uniforms = {
      time: { value: 0 },
      centerPos: { value: this.systemPosition.clone() },
      audioIntensity: { value: 0.3 },
      audioLowFreq: { value: 0.3 },
      audioMidFreq: { value: 0.3 },
      emitDirection: { value: 0 },
      ringAge: { value: 0 },
      pointTexture: { value: this.createParticleTexture() }
    };
    
    // 根据模式选择 Shader
    const vertexShader = this.mode === 'ring' ? ringVertexShader : coneVertexShader;
    
    const material = new THREE.ShaderMaterial({
      uniforms: this.uniforms,
      vertexShader: vertexShader,
      fragmentShader: particleFragmentShader,
      blending: THREE.AdditiveBlending,
      depthTest: false,
      transparent: true
    });
    
    this.particles = new THREE.Points(geometry, material);
    this.scene.add(this.particles);
    
    return this;
  }
  
  createParticleTexture() {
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
    
    const texture = new THREE.CanvasTexture(canvas);
    return texture;
  }
  
  update(deltaTime, centerPos, audioData) {
    if (!this.particles) return;
    
    this.uniforms.time.value += deltaTime;
    // 对于环模式，centerPos 固定不变（使用创建时的位置）
    // 对于锥形模式，centerPos 可以动态更新
    if (this.mode !== 'ring') {
      this.uniforms.centerPos.value.copy(centerPos);
    }
    
    // 更新扩散环年龄
    if (this.mode === 'ring') {
      this.ringAge = (Date.now() - this.birthTime) / 1000; // 秒
      this.uniforms.ringAge.value = this.ringAge;
    }
    
    // 默认音频数据
    const intensity = audioData?.intensity ?? 0.3;
    const lowFreq = audioData?.lowFreq ?? 0.3;
    const midFreq = audioData?.midFreq ?? 0.3;
    
    this.uniforms.audioIntensity.value = intensity;
    this.uniforms.audioLowFreq.value = lowFreq;
    this.uniforms.audioMidFreq.value = midFreq;
    this.uniforms.emitDirection.value += deltaTime * 0.5;
    
    // 更新粒子属性
    const colors = this.particles.geometry.attributes.customColor.array;
    
    for (let i = 0; i < this.maxParticles; i++) {
      // 粒子颜色随音乐变化
      const hue = 0.55 + midFreq * 0.15;
      const lightness = 0.5 + intensity * 0.3;
      const color = new THREE.Color().setHSL(hue, 0.9, lightness);
      
      colors[i * 3] = color.r;
      colors[i * 3 + 1] = color.g;
      colors[i * 3 + 2] = color.b;
    }
    
    this.particles.geometry.attributes.customColor.needsUpdate = true;
  }
  
  setEnabled(enabled) {
    if (this.particles) {
      this.particles.visible = enabled;
    }
  }
}

// 导出
window.GPUParticleSystem = GPUParticleSystem;
