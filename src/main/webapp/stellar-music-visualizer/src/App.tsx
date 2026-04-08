/**
 * @license
 * SPDX-License-Identifier: Apache-2.0
 */

import React, { useEffect, useRef, useState } from 'react';
import * as THREE from 'three';
import { Music, Mic, Upload, Sparkles, Volume2, VolumeX, X, Play, Pause, MousePointer2, Zap, Video, Activity } from 'lucide-react';
import { motion, AnimatePresence } from 'motion/react';

// 声明 window.stellarPlaylistSync
declare global {
  interface Window {
    stellarPlaylistSync?: {
      isConnected: () => boolean;
      getAudioUrl: () => string | null;
      isPlaying: () => boolean;
      markUserInteracted: () => void;
    };
    stellarMirrorAudio?: HTMLAudioElement;
    stellarAudioContext?: AudioContext;
  }
}

// --- Shaders for the Pulse Rings ---
const ringVertexShader = `
  uniform float uTime;
  attribute float aBirthTime;
  attribute vec3 aBirthPosition;
  attribute vec3 aDirection;
  attribute float aSize;
  attribute float aSpeed;
  attribute float aType;
  attribute float aExpansionLimit;
  attribute float aRotationSpeed;
  varying float vLife;
  varying vec3 vColor;
  varying float vType;
  varying float vShape;
  varying float vRotation;
  varying float vIsStreak;
  varying float vSide;

  void main() {
    float maxLife = 10000.0; // Increased for persistent trajectories
    float age = uTime - aBirthTime;
    vType = aType;
    // Only Type 3 (Streaks) should use the world-alignment rotation
    vIsStreak = (aType > 2.5 && aType < 3.5) ? 1.0 : 0.0;
    vSide = aDirection.x; // Pass the side (-1 or 1)
    
    // For streaks, calculate rotation to align billboard with world X-axis
    if (vIsStreak > 0.5) {
      vec3 worldX = vec3(1.0, 0.0, 0.0);
      vec3 viewX = (viewMatrix * vec4(worldX, 0.0)).xyz;
      vRotation = atan(viewX.y, viewX.x);
    } else {
      // Standard particles and notes stay upright or rotate normally
      vRotation = aBirthTime * aRotationSpeed + uTime * aRotationSpeed;
    }
    
    vLife = max(0.0, 1.0 - age / maxLife);
    
    if (age < -0.05 || aBirthTime < 0.0) {
      gl_Position = vec4(0.0, 0.0, 0.0, 1.0);
      return;
    }

    vShape = mod(aSize * 100.0, 6.0); // Use size for shape variety per particle
    
    vec3 pos = aBirthPosition;
    
    // Musical Note Movement (Type 4 & 5)
    if (aType > 3.5) {
      float phase = aRotationSpeed; 
      float freq = 6.0 + mod(aBirthTime * 2.0 + phase * 0.5, 2.0);
      
      if (aType < 4.5) {
        // Type 4: Jumping Comet Notes - Active and bouncy
        pos.x += sin(uTime * freq * 0.3 + phase) * 30.0;
        pos.y += abs(sin(uTime * freq + phase)) * 40.0;
        vRotation = sin(uTime * freq * 1.5 + phase) * 0.5;
      } else {
        // Type 5: Stable Grand Ring Notes - Majestic and steady
        vRotation = sin(uTime * freq * 0.5 + phase) * 0.2;
      }
    }
    
    // Controlled expansion: fast at first, then settles into trajectory
    // We want the expansion to reach a final state quickly and stay there
    float expansionLimit = aExpansionLimit; // Dynamic expansion time
    float t = min(age, expansionLimit) / expansionLimit;
    // Smooth curve that reaches its peak and stays there
    float expansionFactor = (t * (2.0 - t)) * expansionLimit; 
    
    float dist = aSpeed * expansionFactor;
    vec3 dir = aDirection;
    
    // Type 5: Grand Ring Orbital Rotation
    if (aType > 4.5) {
      float orbitalRotation = age * 0.8; // Spin speed
      float s = sin(orbitalRotation);
      float c = cos(orbitalRotation);
      float dx = dir.x;
      float dy = dir.y;
      dir.x = dx * c - dy * s;
      dir.y = dx * s + dy * c;
    }
    
    pos += dir * dist;
    
    // Subtle spiral turbulence - reduced to maintain circular shape
    if (aType < 0.5) {
      float spiral = min(age, expansionLimit) * 0.2; // Reduced from 0.5
      float s = sin(spiral);
      float c = cos(spiral);
      float oldX = pos.x - aBirthPosition.x;
      float oldY = pos.y - aBirthPosition.y;
      pos.x = aBirthPosition.x + (oldX * c - oldY * s);
      pos.y = aBirthPosition.y + (oldX * s + oldY * c);
    }

    vec4 mvPosition = modelViewMatrix * vec4(pos, 1.0);

    float sizeBase = aSize;
    // Bloom effect: Reduced to make particles more compact
    float bloom = 0.8 + smoothstep(0.0, expansionLimit, age) * 0.5; 
    
    // Distance scaling with a stronger base for visibility
    gl_PointSize = sizeBase * bloom * (1200.0 / -mvPosition.z) * (0.5 + vLife * 0.5);
    gl_Position = projectionMatrix * mvPosition;
    
    // Color shift: Vibrant Cyan -> Electric Blue -> Neon Purple
    vec3 c1 = vec3(0.0, 1.0, 1.0); // Vibrant Cyan
    vec3 c2 = vec3(0.0, 0.4, 1.0); // Electric Blue
    vec3 c3 = vec3(0.8, 0.0, 1.0); // Neon Purple
    
    float colorShiftDuration = 25.0;
    float expansionAge = clamp(age / colorShiftDuration, 0.0, 1.0);
    
    if (expansionAge < 0.5) {
      vColor = mix(c1, c2, expansionAge * 2.0);
    } else {
      vColor = mix(c2, c3, (expansionAge - 0.5) * 2.0);
    }
    
    // Flash at birth - more intense
    if (age < 0.15) vColor = mix(vec3(1.5), vColor, age * 6.6);
    
    // Boost contrast for fine particles
    if (aType < 1.5) vColor *= 1.2;
  }
`;

const ringFragmentShader = `
  varying float vLife;
  varying vec3 vColor;
  varying float vType;
  varying float vShape;
  varying float vRotation;
  varying float vIsStreak;
  varying float vSide;

  void main() {
    vec2 uv = gl_PointCoord - vec2(0.5);
    
    // Apply Rotation
    float rot = vRotation;
    // For streaks, we want them to point along their trajectory
    if (vIsStreak > 0.5) {
      // Offset by 90 degrees if needed depending on how the streak is drawn
      rot += 0.0; 
    }
    
    float s_rot = sin(rot);
    float c_rot = cos(rot);
    uv = vec2(uv.x * c_rot - uv.y * s_rot, uv.x * s_rot + uv.y * c_rot);
    
    float d = length(uv);
    
    // Separate handling for different particle types
    if (vType > 3.5) {
      // Type 4: Musical Note (🎵) - Refined with 6 variants and 3D effect
      vec2 uv = gl_PointCoord - vec2(0.5);
      
      // Apply the rhythmic wobble rotation
      float s_rot = sin(vRotation);
      float c_rot = cos(vRotation);
      uv = vec2(uv.x * c_rot - uv.y * s_rot, uv.x * s_rot + uv.y * c_rot);
      
      float noteSDF = 1.0;
      float variant = mod(vShape, 6.0);
      
      // Common SDF primitives
      // Head
      float head1 = length((uv + vec2(0.15, 0.2)) * vec2(1.0, 1.3)) - 0.12;
      float head2 = length((uv + vec2(-0.15, 0.2)) * vec2(1.0, 1.3)) - 0.12;
      
      // Stems
      float stem1 = max(abs(uv.x - 0.1) - 0.03, abs(uv.y - 0.05) - 0.25);
      float stem2 = max(abs(uv.x + 0.2) - 0.03, abs(uv.y - 0.05) - 0.25);
      
      // Bars/Flags
      float bar1 = max(abs(uv.y - 0.2 + uv.x * 0.1) - 0.04, abs(uv.x + 0.05) - 0.25);
      float bar2 = max(abs(uv.y - 0.1 + uv.x * 0.1) - 0.04, abs(uv.x + 0.05) - 0.25);
      float flag = max(abs(uv.y - 0.2 + (uv.x-0.1) * 0.6) - 0.04, abs(uv.x - 0.2) - 0.1);
      
      if (variant < 1.0) { // ♪ (Single note with flag)
        noteSDF = min(head1, min(stem1, flag));
      } else if (variant < 2.0) { // ♫ (Double note with bar)
        noteSDF = min(min(head1, head2), min(min(stem1, stem2), bar1));
      } else if (variant < 3.0) { // ♬ (Double note with double bar)
        noteSDF = min(min(head1, head2), min(min(stem1, stem2), min(bar1, bar2)));
      } else if (variant < 4.0) { // ♩ (Quarter note)
        noteSDF = min(head1, stem1);
      } else if (variant < 5.0) { // 🎵 (Single note with high flag)
        float highFlag = max(abs(uv.y - 0.25 + (uv.x-0.1) * 0.8) - 0.05, abs(uv.x - 0.25) - 0.15);
        noteSDF = min(head1, min(stem1, highFlag));
      } else { // 🎶 (Triple variant / offset double)
        float head3 = length((uv + vec2(0.0, 0.0)) * vec2(1.0, 1.3)) - 0.1;
        noteSDF = min(min(head1, head2), head3);
      }
      
      // 3D Effect: Thickness and Bevel
      // Main shape
      float mainShape = smoothstep(0.02, 0.0, noteSDF);
      
      // Shadow/Thickness (offset SDF)
      float shadow = smoothstep(0.02, 0.0, noteSDF + 0.05);
      
      // Bevel/Highlight
      float bevel = smoothstep(-0.02, 0.02, noteSDF) * (1.0 - smoothstep(0.02, 0.06, noteSDF));
      
      if (max(mainShape, shadow) < 0.01) discard;
      
      // Multi-color support based on variant
      vec3 baseColor = vec3(1.0, 0.0, 0.8); // Default Magenta
      if (variant < 1.0) baseColor = vec3(1.0, 0.2, 0.2);      // Vibrant Red
      else if (variant < 2.0) baseColor = vec3(0.2, 1.0, 0.2); // Vibrant Green
      else if (variant < 3.0) baseColor = vec3(0.2, 0.5, 1.0); // Vibrant Blue
      else if (variant < 4.0) baseColor = vec3(1.0, 1.0, 0.0); // Vibrant Yellow
      else if (variant < 5.0) baseColor = vec3(0.0, 1.0, 1.0); // Vibrant Cyan
      else baseColor = vec3(1.0, 0.0, 1.0);                   // Vibrant Pink
      
      vec3 shadowColor = baseColor * 0.3;
      vec3 highlightColor = vec3(1.0, 0.9, 1.0);
      
      vec3 finalColor = mix(shadowColor, baseColor, mainShape);
      finalColor = mix(finalColor, highlightColor, bevel * 0.5);
      
      gl_FragColor = vec4(finalColor, vLife * max(mainShape, shadow * 0.5));
      return;
    } else if (vType > 2.5) {
      // Type 3: Simple Meteor Ribs - Clean horizontal white lines
      vec2 uv = gl_PointCoord - vec2(0.5);
      
      // Apply calculated rotation to counteract billboard rotation
      float s_rot = sin(vRotation);
      float c_rot = cos(vRotation);
      uv = vec2(uv.x * c_rot - uv.y * s_rot, uv.x * s_rot + uv.y * c_rot);
      
      // Horizontal line: thin in Y, long in X
      float width = 0.01;
      float edge = 0.005;
      
      // STAGGER MASK: Only show the side matching vSide
      // If vSide > 0 (Right), only show uv.x > 0
      // If vSide < 0 (Left), only show uv.x < 0
      float sideMask = (vSide > 0.0) ? smoothstep(-0.01, 0.01, uv.x) : smoothstep(0.01, -0.01, uv.x);
      
      float streak = smoothstep(width, edge, abs(uv.y)) * smoothstep(0.5, 0.4, abs(uv.x)) * sideMask;
      
      if (streak < 0.01) discard;
      
      vec3 streakColor = vec3(1.0, 1.0, 1.0); // Pure White
      gl_FragColor = vec4(streakColor, vLife * streak * 0.4); // Reduced opacity from 0.9 to 0.4
      return;
    } else if (vType > 1.5) {
      // Type 2: Shapes - Ultra sharp with 3D feel
      float shape = 0.0;
      float s = mod(vShape, 5.0); // Support 5 shapes
      
      if (s < 1.0) {
        // Triangle
        shape = smoothstep(0.401, 0.399, uv.y + abs(uv.x) * 1.5) * smoothstep(-0.301, -0.299, uv.y);
      } else if (s < 2.0) {
        // Square
        shape = smoothstep(0.401, 0.399, max(abs(uv.x), abs(uv.y)));
      } else if (s < 3.0) {
        // Diamond / Star
        shape = smoothstep(0.401, 0.399, abs(uv.x) + abs(uv.y));
      } else if (s < 4.0) {
        // Hexagon
        float d_hex = max(abs(uv.x) * 0.866 + abs(uv.y) * 0.5, abs(uv.y));
        shape = smoothstep(0.401, 0.399, d_hex);
      } else {
        // Cross
        float bar1 = smoothstep(0.101, 0.099, abs(uv.x)) * smoothstep(0.401, 0.399, abs(uv.y));
        float bar2 = smoothstep(0.101, 0.099, abs(uv.y)) * smoothstep(0.401, 0.399, abs(uv.x));
        shape = max(bar1, bar2);
      }
      
      if (shape < 0.1) discard;
      
      // 3D Shading Effect
      // Use the distance from center and rotation to create a "bevel" or "rim"
      float bevel = smoothstep(0.3, 0.4, shape * (1.0 - d * 0.5));
      vec3 finalColor = vColor;
      
      // Shape-specific color shifts for more variety
      if (s < 1.0) finalColor = mix(finalColor, vec3(1.0, 0.8, 0.0), 0.5); // Gold tint
      else if (s < 2.0) finalColor = mix(finalColor, vec3(0.0, 1.0, 0.5), 0.5); // Emerald tint
      else if (s < 3.0) finalColor = mix(finalColor, vec3(1.0, 0.2, 0.5), 0.5); // Ruby tint
      
      // Add a "shimmer" based on rotation
      float shimmer = pow(max(0.0, dot(normalize(uv), vec2(c_rot, s_rot))), 4.0) * 0.5;
      
      gl_FragColor = vec4(finalColor + shimmer, vLife * 0.5 * shape * bevel); 
    } else {
      // Circle
      float ring = smoothstep(0.5, 0.49, d) - smoothstep(0.48, 0.47, d);
      float dot = smoothstep(0.12, 0.08, d);
      float finalD = mix(dot, ring, vType); 
      if (finalD < 0.01) discard;
      float glow = exp(-d * 10.0) * 0.15;
      float alpha = vLife * (finalD + glow) * 0.4; 
      gl_FragColor = vec4(vColor, alpha);
    }
  }
`;

export default function App() {
  const containerRef = useRef<HTMLDivElement>(null);
  const audioContextRef = useRef<AudioContext | null>(null);
  const analyserRef = useRef<AnalyserNode | null>(null);
  const sourceRef = useRef<AudioBufferSourceNode | MediaStreamAudioSourceNode | null>(null);
  const animationFrameRef = useRef<number>(0);
  
  // Three.js Refs
  const sceneRef = useRef<THREE.Scene | null>(null);
  const cameraRef = useRef<THREE.PerspectiveCamera | null>(null);
  const rendererRef = useRef<THREE.WebGLRenderer | null>(null);
  const cometRef = useRef<THREE.Group | null>(null);
  const particlesRef = useRef<THREE.Points | null>(null);
  const starsRef = useRef<THREE.Points | null>(null);
  const gridRef = useRef<THREE.GridHelper | null>(null);
  const lastSpawnZRef = useRef<number>(0);
  const lastStreakZRef = useRef<number>(0);
  
  // Camera System State
  const cameraStateRef = useRef({
    mode: 'Chase',
    lastModeChange: 0,
    targetOffset: new THREE.Vector3(0, 25, 100),
    targetLookAt: new THREE.Vector3(0, 0, -50),
    currentOffset: new THREE.Vector3(0, 25, 100),
    currentLookAt: new THREE.Vector3(0, 0, -50),
    orbitAngle: 0,
    orbitSpeed: 0.4,
    freeYaw: 0,
    freePitch: 0.2,
    freeDistance: 800,
    isFreeLook: false,
  });

  const cameraModes = [
    { name: 'Chase', getOffset: () => new THREE.Vector3(0, 100, 500), getLookAt: () => new THREE.Vector3(0, 0, -200) },
    { name: 'Side', getOffset: () => new THREE.Vector3(800, 100, 0), getLookAt: () => new THREE.Vector3(0, 0, 0) },
    { name: 'Front', getOffset: () => new THREE.Vector3(0, 100, -1200), getLookAt: () => new THREE.Vector3(0, 0, 0) },
    { name: 'Top', getOffset: () => new THREE.Vector3(0, 1500, 300), getLookAt: () => new THREE.Vector3(0, 0, 0) },
    { name: 'Orbit', getOffset: (angle: number) => new THREE.Vector3(Math.cos(angle) * 800, 200, Math.sin(angle) * 800), getLookAt: () => new THREE.Vector3(0, 0, 0) },
    { name: 'CloseUp', getOffset: () => new THREE.Vector3(0, 30, 150), getLookAt: () => new THREE.Vector3(0, 0, -80) },
    { name: 'Wide', getOffset: () => new THREE.Vector3(0, 800, 2500), getLookAt: () => new THREE.Vector3(0, 0, -500) },
    { name: 'DynamicSide', getOffset: (angle: number) => new THREE.Vector3(Math.cos(angle * 0.5) * 600, 100 + Math.sin(angle) * 150, Math.sin(angle * 0.5) * 600), getLookAt: () => new THREE.Vector3(0, 0, 0) },
    { 
      name: 'FreeLook', 
      getOffset: (angle: number, yaw: number = 0, pitch: number = 0, dist: number = 800) => {
        const x = Math.sin(yaw) * Math.cos(pitch) * dist;
        const y = Math.sin(pitch) * dist;
        const z = Math.cos(yaw) * Math.cos(pitch) * dist;
        return new THREE.Vector3(x, y, z);
      }, 
      getLookAt: () => new THREE.Vector3(0, 0, 0) 
    },
  ];

  const SPAWN_INTERVAL_Z = 80; // Spawn a ring every 80 units for denser trail
  const zDisplayRef = useRef<HTMLSpanElement>(null);
  const audioDataRef = useRef<Uint8Array | null>(null);
  
  // Particle Pool Management
  const MAX_PARTICLES = 1500000; // Maximized for full song trajectory persistence
  const particleIndex = useRef(0);
  const streakSideRef = useRef<number>(1); // 1 for right, -1 for left
  const frameCount = useRef(0);
  const lastGrandRingTimeRef = useRef(0);
  const birthTimesRef = useRef(new Float32Array(MAX_PARTICLES).fill(-1.0));
  const birthPositionsRef = useRef(new Float32Array(MAX_PARTICLES * 3));
  const directionsRef = useRef(new Float32Array(MAX_PARTICLES * 3));
  const speedsRef = useRef(new Float32Array(MAX_PARTICLES));
  const typesRef = useRef(new Float32Array(MAX_PARTICLES));
  const expansionLimitsRef = useRef(new Float32Array(MAX_PARTICLES));
  const rotationSpeedsRef = useRef(new Float32Array(MAX_PARTICLES));

  const [isPlaying, setIsPlaying] = useState(false);
  const [isPaused, setIsPaused] = useState(false);
  const [isMuted, setIsMuted] = useState(false);
  const [isSplit, setIsSplit] = useState(false);
  const [showIntro, setShowIntro] = useState(true);
  const [status, setStatus] = useState("Ready");
  const [audioFile, setAudioFile] = useState<File | null>(null);
  const [isCinematic, setIsCinematic] = useState(true);
  const [splitFactor, setSplitFactor] = useState(0);
  const [syncStatus, setSyncStatus] = useState<{ connected: boolean; audioUrl: string | null; songName: string | null }>({
    connected: false,
    audioUrl: null,
    songName: null
  });

  const isPlayingRef = useRef(false);
  const isPausedRef = useRef(false);
  const isMutedRef = useRef(false);
  const isSplitRef = useRef(false);
  const isCinematicRef = useRef(true);
  const splitFactorRef = useRef(0); // 0 to 1
  const gainNodeRef = useRef<GainNode | null>(null);
  const lastUIUpdateRef = useRef(0);

  // Color state for audio-reactive shifting
  const cometColorRef = useRef(new THREE.Color(0x00ffff));
  const targetColorRef = useRef(new THREE.Color(0x00ffff));

  useEffect(() => { isPlayingRef.current = isPlaying; }, [isPlaying]);
  useEffect(() => { isPausedRef.current = isPaused; }, [isPaused]);
  useEffect(() => { isSplitRef.current = isSplit; }, [isSplit]);
  useEffect(() => { 
    isMutedRef.current = isMuted;
    if (gainNodeRef.current) {
      gainNodeRef.current.gain.setTargetAtTime(isMuted ? 0 : 1, audioContextRef.current?.currentTime || 0, 0.1);
    }
  }, [isMuted]);

  // --- Initialize Scene & Animation ---
  useEffect(() => {
    if (!containerRef.current || rendererRef.current) return;

    const scene = new THREE.Scene();
    scene.background = new THREE.Color(0x020205);
    sceneRef.current = scene;

    // Add Nebula Background
    const nebulaGeo = new THREE.SphereGeometry(20000, 32, 32);
    const nebulaMat = new THREE.ShaderMaterial({
      side: THREE.BackSide,
      transparent: true,
      uniforms: { uTime: { value: 0 } },
      vertexShader: `
        varying vec3 vPos;
        void main() {
          vPos = position;
          gl_Position = projectionMatrix * modelViewMatrix * vec4(position, 1.0);
        }
      `,
      fragmentShader: `
        varying vec3 vPos;
        uniform float uTime;
        void main() {
          vec3 dir = normalize(vPos);
          float n = sin(dir.x * 1.5 + uTime * 0.05) * cos(dir.y * 1.5) * sin(dir.z * 1.5);
          vec3 color = mix(vec3(0.01, 0.0, 0.03), vec3(0.0, 0.02, 0.06), n * 0.5 + 0.5);
          gl_FragColor = vec4(color, 0.4);
        }
      `
    });
    const nebula = new THREE.Mesh(nebulaGeo, nebulaMat);
    nebula.name = 'nebula';
    scene.add(nebula);

    const camera = new THREE.PerspectiveCamera(75, window.innerWidth / window.innerHeight, 0.1, 50000);
    cameraRef.current = camera;

    // WebGL Support Check
    const isWebGLAvailable = () => {
      try {
        const canvas = document.createElement('canvas');
        const gl = canvas.getContext('webgl') || canvas.getContext('experimental-webgl');
        return !!gl;
      } catch (e) {
        return false;
      }
    };

    if (!isWebGLAvailable()) {
      setStatus("WEBGL NOT SUPPORTED OR DISABLED ON THIS DEVICE");
      return;
    }

    const renderer = new THREE.WebGLRenderer({ 
      antialias: false,
      alpha: true,
      stencil: false,
      depth: true,
      precision: "mediump",
      failIfMajorPerformanceCaveat: false
    });
    renderer.setSize(window.innerWidth, window.innerHeight);
    renderer.setPixelRatio(Math.min(window.devicePixelRatio, 1.5)); // Further reduce for stability
    renderer.domElement.style.position = 'absolute';
    renderer.domElement.style.top = '0';
    renderer.domElement.style.left = '0';
    renderer.domElement.style.width = '100%';
    renderer.domElement.style.height = '100%';
    
    // Handle context loss
    const canvas = renderer.domElement;
    const handleContextLost = (event: Event) => {
      event.preventDefault();
      console.warn('WebGL Context Lost');
      setStatus("GPU OVERLOADED - RELOADING...");
      setTimeout(() => window.location.reload(), 1000);
    };
    canvas.addEventListener('webglcontextlost', handleContextLost, false);

    if (containerRef.current) {
      containerRef.current.appendChild(canvas);
    }
    rendererRef.current = renderer;

    // Comet Object
    const cometGroup = new THREE.Group();
    const subCometGroups: THREE.Group[] = [];
    const horizontalOffsets = [0, -2, -1, 1, 2]; 
    
    const MAX_TRAIL_POINTS = 120; // Longer trail for better visibility
    const createCometHead = (index: number) => {
      const group = new THREE.Group();
      
      // Glowing Core
      const coreGeo = new THREE.IcosahedronGeometry(2, 3);
      const coreMat = new THREE.MeshBasicMaterial({ color: 0xffffff, transparent: true, opacity: 1.0 });
      const core = new THREE.Mesh(coreGeo, coreMat);
      group.add(core);

      // Inner Glow
      const innerGlowGeo = new THREE.IcosahedronGeometry(4, 2);
      const innerGlowMat = new THREE.MeshBasicMaterial({ color: 0x00ffff, transparent: true, opacity: 0.3, wireframe: true });
      const innerGlow = new THREE.Mesh(innerGlowGeo, innerGlowMat);
      group.add(innerGlow);
      
      // DYNAMIC RIBBON TRAIL (The Trajectory itself)
      const trailGeo = new THREE.BufferGeometry();
      const positions = new Float32Array(MAX_TRAIL_POINTS * 2 * 3); 
      const uvs = new Float32Array(MAX_TRAIL_POINTS * 2 * 2);
      
      for (let i = 0; i < MAX_TRAIL_POINTS; i++) {
        const ratio = i / (MAX_TRAIL_POINTS - 1);
        uvs[i * 4] = ratio; uvs[i * 4 + 1] = 0;
        uvs[i * 4 + 2] = ratio; uvs[i * 4 + 3] = 1;
      }
      
      trailGeo.setAttribute('position', new THREE.BufferAttribute(positions, 3));
      trailGeo.setAttribute('uv', new THREE.BufferAttribute(uvs, 2));
      
      const trailMat = new THREE.ShaderMaterial({
        transparent: true,
        blending: THREE.AdditiveBlending,
        side: THREE.DoubleSide,
        depthWrite: false,
        uniforms: {
          uColor: { value: new THREE.Color(0x00ffff) },
          uOpacity: { value: 0.6 }
        },
        vertexShader: `
          varying vec2 vUv;
          void main() {
            vUv = uv;
            gl_Position = projectionMatrix * modelViewMatrix * vec4(position, 1.0);
          }
        `,
        fragmentShader: `
          uniform vec3 uColor;
          uniform float uOpacity;
          varying vec2 vUv;
          void main() {
            // Smooth fade along the tail
            float fade = pow(1.0 - vUv.x, 1.2);
            float edgeFade = sin(vUv.y * 3.14159);
            gl_FragColor = vec4(uColor, uOpacity * fade * edgeFade);
          }
        `
      });

      const trailMesh = new THREE.Mesh(trailGeo, trailMat);
      trailMesh.frustumCulled = false; 
      // Add to scene directly for world-space trajectory
      scene.add(trailMesh);
      
      group.userData.trailMesh = trailMesh;
      group.userData.history = []; 
      
      return group;
    };

    // Create 5 heads (1 center, 4 surrounding)
    for (let i = 0; i < 5; i++) {
      const head = createCometHead(i);
      head.userData.horizontalOffset = horizontalOffsets[i];
      cometGroup.add(head);
      subCometGroups.push(head);
    }
    
    scene.add(cometGroup);
    cometRef.current = cometGroup;

    // Starfield Background
    const starGeo = new THREE.BufferGeometry();
    const starCount = 12000;
    const starPos = new Float32Array(starCount * 3);
    for(let i=0; i<starCount; i++) {
      starPos[i*3] = (Math.random() - 0.5) * 8000;
      starPos[i*3+1] = (Math.random() - 0.5) * 8000;
      starPos[i*3+2] = (Math.random() - 0.5) * 30000 - 15000;
    }
    starGeo.setAttribute('position', new THREE.BufferAttribute(starPos, 3));
    const starMat = new THREE.PointsMaterial({ color: 0xffffff, size: 3.0, transparent: true, opacity: 0.8 });
    const stars = new THREE.Points(starGeo, starMat);
    stars.frustumCulled = false;
    scene.add(stars);
    starsRef.current = stars;

    // Grid Floor
    const gridHelper = new THREE.GridHelper(30000, 120, 0x4444ff, 0x111133);
    gridHelper.frustumCulled = false;
    gridHelper.position.y = -80;
    gridHelper.position.z = -15000;
    scene.add(gridHelper);
    gridRef.current = gridHelper;

    // Particle System
    const geometry = new THREE.BufferGeometry();
    geometry.setAttribute('position', new THREE.BufferAttribute(new Float32Array(MAX_PARTICLES * 3), 3));
    geometry.setAttribute('aBirthTime', new THREE.BufferAttribute(birthTimesRef.current, 1));
    geometry.setAttribute('aBirthPosition', new THREE.BufferAttribute(birthPositionsRef.current, 3));
    geometry.setAttribute('aDirection', new THREE.BufferAttribute(directionsRef.current, 3));
    geometry.setAttribute('aSpeed', new THREE.BufferAttribute(speedsRef.current, 1));
    geometry.setAttribute('aType', new THREE.BufferAttribute(typesRef.current, 1));
    geometry.setAttribute('aExpansionLimit', new THREE.BufferAttribute(expansionLimitsRef.current, 1));
    geometry.setAttribute('aRotationSpeed', new THREE.BufferAttribute(rotationSpeedsRef.current, 1));
    
    const sizes = new Float32Array(MAX_PARTICLES);
    for(let i=0; i<MAX_PARTICLES; i++) sizes[i] = Math.random() * 10 + 5;
    geometry.setAttribute('aSize', new THREE.BufferAttribute(sizes, 1));

    const material = new THREE.ShaderMaterial({
      uniforms: { uTime: { value: 0 } },
      vertexShader: ringVertexShader,
      fragmentShader: ringFragmentShader,
      transparent: true,
      blending: THREE.AdditiveBlending,
      depthWrite: false,
    });

    const points = new THREE.Points(geometry, material);
    points.frustumCulled = false; // Prevent culling as we move far from origin
    scene.add(points);
    particlesRef.current = points;

    const emitGrandRing = (centerPos: THREE.Vector3, time: number, intensity: number) => {
      const splitVal = splitFactorRef.current;
      // Triggered on pulse for "diffusion" shockwave feel
      if (splitVal > 0.1) {
        const noteCount = 120; // Restored density for a solid ring
        const rotationOffset = time * 0.8; 

        for (let i = 0; i < noteCount; i++) {
          const idx = (particleIndex.current + i) % MAX_PARTICLES;
          const angle = (i / noteCount) * Math.PI * 2 + rotationOffset;
          
          // Start from the leading center point (Negative Z is forward)
          birthPositionsRef.current[idx * 3] = centerPos.x;
          birthPositionsRef.current[idx * 3 + 1] = centerPos.y;
          birthPositionsRef.current[idx * 3 + 2] = centerPos.z - 20; // Almost exactly at the leading edge
          
          birthTimesRef.current[idx] = time;
          
          const tx = -Math.sin(angle);
          const ty = Math.cos(angle);
          const radialX = Math.cos(angle);
          const radialY = Math.sin(angle);
          
          // Shockwave: Strong radial expansion
          const expandWeight = 0.95; 
          const rotateWeight = 0.05;
          
          // MASSIVE speed for the "diffusion" shockwave
          const pSpeed = 150.0 + intensity * 250.0;
          directionsRef.current[idx * 3] = radialX * expandWeight + tx * rotateWeight;
          directionsRef.current[idx * 3 + 1] = radialY * expandWeight + ty * rotateWeight;
          
          // Forward velocity logic: 
          // Comet moves at ~120-370 in negative Z. 
          // We move at -400 to stay just ahead but not pull away too fast.
          directionsRef.current[idx * 3 + 2] = -400.0 / pSpeed; 
          
          speedsRef.current[idx] = pSpeed;
          typesRef.current[idx] = 5.0; // Stable Grand Ring Note
          expansionLimitsRef.current[idx] = 6.0; // Massive range
          rotationSpeedsRef.current[idx] = Math.random() * 10.0; 
          
          particlesRef.current?.geometry.attributes.aSize.setX(idx, 18 + Math.random() * 12); 
        }
        particleIndex.current = (particleIndex.current + noteCount) % MAX_PARTICLES;
      }
    };

    const emitRing = (pos: THREE.Vector3, time: number, intensity: number, isPulse: boolean) => {
      frameCount.current++;

      // Increased layer count for a denser, more conical volume
      const layerCount = isPulse ? Math.floor(10 + intensity * 6) : 3;
      const ringCountPerLayer = isPulse ? 35 : 12; 
      const tailCount = 4;
      const noteCount = isPulse ? 0 : 2; 
      
      const totalParticlesForThisCall = (ringCountPerLayer * layerCount) + tailCount + noteCount + 1;
      const baseExpansionSpeed = isPulse ? 6.0 : 3.0; 

      // ULTRA EXTREME CONTRAST: 
      // Using 6th power means quiet parts are almost zero, and only peak beats explode.
      const randomFactor = 0.8 + Math.random() * 0.4; 
      const dynamicScale = (0.005 + Math.pow(intensity, 6.0) * 25.0) * randomFactor; 
      
      const particleSizeBase = 0.5 + intensity * 2.5; 
      
      // Dynamic expansion time: instant for small rings, slow for giant ones
      const dynamicExpansionLimit = 0.15 + intensity * 3.0; 

      for (let l = 0; l < layerCount; l++) {
        const isShapeLayer = isPulse && (l >= layerCount - 2); // Top 2 layers as shapes
        
        // layerScale creates the "flare" of the cone - reduced to prevent it getting too big
        // We want a sharp tip (l=0) and a controlled expansion
        const layerScale = 0.15 + l * 0.12; 
        const layerSpeedMult = isShapeLayer ? (1.0 + l * 0.04) : (1.0 + l * 0.08); 
        
        for (let i = 0; i < ringCountPerLayer; i++) {
          const idx = (particleIndex.current + (l * ringCountPerLayer) + i) % MAX_PARTICLES;
          birthTimesRef.current[idx] = time;
          
          // Initial radius contrast: from almost 0 to a wide start
          // Reduced minRadius and multiplier to keep the geometry tight
          const minRadius = (0.05 + Math.pow(intensity, 2.0) * 35) * (1.0 + l * 0.04); 
          const angle = Math.random() * Math.PI * 2;
          birthPositionsRef.current[idx * 3] = pos.x + Math.cos(angle) * minRadius;
          birthPositionsRef.current[idx * 3 + 1] = pos.y + Math.sin(angle) * minRadius;
          
          // Increased Z offset to stretch the cone and make it more prominent
          // The tip (l=0) is at the comet position, subsequent layers move back
          birthPositionsRef.current[idx * 3 + 2] = pos.z + l * 12.0; 

          typesRef.current[idx] = isShapeLayer ? 2 : 0; // Shapes or Rings
          expansionLimitsRef.current[idx] = dynamicExpansionLimit;
          rotationSpeedsRef.current[idx] = isShapeLayer ? (Math.random() - 0.5) * 10.0 : 0;
          directionsRef.current[idx * 3] = Math.cos(angle) * layerScale;
          directionsRef.current[idx * 3 + 1] = Math.sin(angle) * layerScale;
          directionsRef.current[idx * 3 + 2] = isShapeLayer ? (Math.random() - 0.5) * 0.5 : 0; 
          speedsRef.current[idx] = baseExpansionSpeed * layerSpeedMult * dynamicScale;
          
          // Capped size for shapes - Reduced to prevent them from being too big
          const size = isShapeLayer ? Math.min(8, 3 + intensity * 5) : (particleSizeBase * (1.0 + Math.random() * 0.6));
          geometry.attributes.aSize.setX(idx, size);
        }
      }
      
      // Update attributes
      geometry.attributes.aBirthTime.needsUpdate = true;
      geometry.attributes.aBirthPosition.needsUpdate = true;
      geometry.attributes.aDirection.needsUpdate = true;
      geometry.attributes.aSpeed.needsUpdate = true;
      geometry.attributes.aType.needsUpdate = true;
      geometry.attributes.aExpansionLimit.needsUpdate = true;
      geometry.attributes.aRotationSpeed.needsUpdate = true;
      geometry.attributes.aSize.needsUpdate = true;

      // Add Tail and Notes
      const offset = ringCountPerLayer * layerCount;
      
      for (let i = 0; i < tailCount + noteCount; i++) {
        const idx = (particleIndex.current + offset + i) % MAX_PARTICLES; 
        birthTimesRef.current[idx] = time;
        birthPositionsRef.current[idx * 3] = pos.x;
        birthPositionsRef.current[idx * 3 + 1] = pos.y;
        birthPositionsRef.current[idx * 3 + 2] = pos.z;

        if (i < tailCount) {
          typesRef.current[idx] = 1; // Tail
          const angle = Math.random() * Math.PI * 2;
          const r = 0.2 + Math.random() * 1.5;
          directionsRef.current[idx * 3] = Math.cos(angle) * r;
          directionsRef.current[idx * 3 + 1] = Math.sin(angle) * r;
          directionsRef.current[idx * 3 + 2] = 0;
          speedsRef.current[idx] = 0.1;
          geometry.attributes.aSize.setX(idx, 3);
        } else {
          typesRef.current[idx] = 2; // Notes
          const angle = Math.random() * Math.PI * 2;
          const dist = 5 + Math.random() * 50 * intensity;
          directionsRef.current[idx * 3] = Math.cos(angle) * dist;
          directionsRef.current[idx * 3 + 1] = Math.sin(angle) * dist;
          directionsRef.current[idx * 3 + 2] = (Math.random() - 0.5) * 3.0;
          speedsRef.current[idx] = baseExpansionSpeed * 0.3;
          geometry.attributes.aSize.setX(idx, 4 + intensity * 6);
        }
      }

      particleIndex.current = (particleIndex.current + totalParticlesForThisCall) % MAX_PARTICLES;
      
      geometry.attributes.aBirthTime.needsUpdate = true;
      geometry.attributes.aBirthPosition.needsUpdate = true;
      geometry.attributes.aDirection.needsUpdate = true;
      geometry.attributes.aSpeed.needsUpdate = true;
      geometry.attributes.aType.needsUpdate = true;
      geometry.attributes.aSize.needsUpdate = true;
    };

    const emitConnectingRibs = (pos: THREE.Vector3, time: number, intensity: number) => {
      const centerPos = new THREE.Vector3();
      subCometGroups[0].getWorldPosition(centerPos);
      
      // Emit multiple particles along a curve (Quadratic Bezier)
      const segments = 12; // More segments for smoother curve
      const bulgeAmount = 200 * splitFactorRef.current;
      
      // Control point for the curve - bows inwards towards the center trail
      const midPoint = new THREE.Vector3().lerpVectors(pos, centerPos, 0.5);
      // Bulge direction: perpendicular to the line between pos and centerPos
      const bulge = new THREE.Vector3(0, bulgeAmount * 0.3, bulgeAmount * 0.5);
      const controlPoint = midPoint.add(bulge);

      for (let i = 0; i <= segments; i++) {
        const t = i / segments;
        const p = new THREE.Vector3();
        const mt = 1 - t;
        p.addScaledVector(pos, mt * mt);
        p.addScaledVector(controlPoint, 2 * mt * t);
        p.addScaledVector(centerPos, t * t);

        const idx = particleIndex.current % MAX_PARTICLES;
        birthTimesRef.current[idx] = time;
        birthPositionsRef.current[idx * 3] = p.x;
        birthPositionsRef.current[idx * 3 + 1] = p.y;
        birthPositionsRef.current[idx * 3 + 2] = p.z;
        
        typesRef.current[idx] = 2; // Shapes
        directionsRef.current[idx * 3] = (Math.random() - 0.5) * 0.05;
        directionsRef.current[idx * 3 + 1] = (Math.random() - 0.5) * 0.05;
        directionsRef.current[idx * 3 + 2] = (Math.random() - 0.5) * 0.05;
        
        speedsRef.current[idx] = 1; 
        expansionLimitsRef.current[idx] = 0.15; 
        rotationSpeedsRef.current[idx] = Math.random() * 1;
        
        geometry.attributes.aSize.setX(idx, 1.2 + intensity * 1.5);
        particleIndex.current = (particleIndex.current + 1) % MAX_PARTICLES;
      }
    };

    const emitStreaks = (pos: THREE.Vector3, time: number, intensity: number) => {
      const noteCount = 2 + Math.floor(Math.random() * 2); // 2 to 3 notes per streak
      const streakCount = 1 + noteCount; // 1 Line + 2-3 Notes
      
      // 1. Emit Line
      const lineIdx = particleIndex.current % MAX_PARTICLES;
      birthTimesRef.current[lineIdx] = time;
      birthPositionsRef.current[lineIdx * 3] = pos.x;
      birthPositionsRef.current[lineIdx * 3 + 1] = pos.y;
      birthPositionsRef.current[lineIdx * 3 + 2] = pos.z + 120; 
      typesRef.current[lineIdx] = 3; 
      directionsRef.current[lineIdx * 3] = streakSideRef.current;
      directionsRef.current[lineIdx * 3 + 1] = 0;
      directionsRef.current[lineIdx * 3 + 2] = 0; 
      speedsRef.current[lineIdx] = 0; 
      expansionLimitsRef.current[lineIdx] = 1.0; 
      rotationSpeedsRef.current[lineIdx] = 0;
      const streakLength = 40 + intensity * 180;
      geometry.attributes.aSize.setX(lineIdx, streakLength);

      // 2. Emit Musical Notes
      for (let i = 0; i < noteCount; i++) {
        const noteIdx = (particleIndex.current + 1 + i) % MAX_PARTICLES;
        birthTimesRef.current[noteIdx] = time;
        birthPositionsRef.current[noteIdx * 3] = pos.x;
        birthPositionsRef.current[noteIdx * 3 + 1] = pos.y;
        // Offset notes slightly in Z so they appear at different points on the streak
        birthPositionsRef.current[noteIdx * 3 + 2] = pos.z + 120 + (i * 35); 
        typesRef.current[noteIdx] = 4; // Type 4: Musical Note
        directionsRef.current[noteIdx * 3] = streakSideRef.current;
        directionsRef.current[noteIdx * 3 + 1] = 0;
        directionsRef.current[noteIdx * 3 + 2] = 0; 
        speedsRef.current[noteIdx] = 0; 
        expansionLimitsRef.current[noteIdx] = 1.0; 
        // Use rotation speed as a unique phase offset for interleaved movement
        rotationSpeedsRef.current[noteIdx] = i * 2.1 + Math.random() * 5.0; 
        
        // Dynamic size: Further reduced as requested
        const noteSize = 6 + intensity * 18; 
        geometry.attributes.aSize.setX(noteIdx, noteSize); 
      }
      
      // Toggle side for next emission
      streakSideRef.current *= -1;
      
      particleIndex.current = (particleIndex.current + streakCount) % MAX_PARTICLES;
      
      geometry.attributes.aBirthTime.needsUpdate = true;
      geometry.attributes.aBirthPosition.needsUpdate = true;
      geometry.attributes.aDirection.needsUpdate = true;
      geometry.attributes.aSpeed.needsUpdate = true;
      geometry.attributes.aType.needsUpdate = true;
      geometry.attributes.aSize.needsUpdate = true;
      geometry.attributes.aExpansionLimit.needsUpdate = true;
    };

    let lastTime = 0;
    let lastBeatTime = 0;

    const animate = (now: number) => {
      animationFrameRef.current = requestAnimationFrame(animate);
      
      if (lastTime === 0) {
        lastTime = now;
        return;
      }
      const dt = Math.min((now - lastTime) * 0.001, 0.1);
      lastTime = now;
      const time = now * 0.001;

      if (!cometGroup || !camera || !points) return;

      let lowFreqAvg = 0;
      let midFreqAvg = 0;

      if (analyserRef.current && audioDataRef.current) {
        analyserRef.current.getByteFrequencyData(audioDataRef.current);
        let lowSum = 0;
        for (let i = 0; i < 15; i++) lowSum += audioDataRef.current[i];
        lowFreqAvg = lowSum / 15;

        let midSum = 0;
        for (let i = 20; i < 60; i++) midSum += audioDataRef.current[i];
        midFreqAvg = midSum / 40;
      }

      // Move Comet - Continues even when paused
      if (isPlayingRef.current) {
        const speed = 120 + (lowFreqAvg / 255) * 250;
        cometGroup.position.z -= speed * dt;
      }

      // Split Logic
      const targetSplit = isSplitRef.current ? 1.0 : 0.0;
      // Moderate speed for a smooth, visible S-curve branching
      splitFactorRef.current += (targetSplit - splitFactorRef.current) * dt * 0.3;
      
      // Auto-split on intense bass
      if (lowFreqAvg > 240 && !isSplitRef.current && Math.random() > 0.98) {
        setIsSplit(true);
        setTimeout(() => setIsSplit(false), 4000 + Math.random() * 4000);
      }

      // Position Sub-Comets
      const pulse = 1 + (lowFreqAvg / 255) * 0.8;
      
      const f = splitFactorRef.current;
      // S-Curve interpolation (Smoothstep)
      const sCurve = f * f * (3 - 2 * f);
      
      // Calculate split velocity for angular alignment
      const splitVelFactor = (targetSplit - f) * 0.3;

      subCometGroups.forEach((head, i) => {
        // S-CURVE PATH LOGIC (Matching User Diagram):
        const targetX = horizontalOffsets[i] * 450;
        const x = targetX * sCurve;
        
        // TRAILING V-SHAPE (Middle Leads):
        // Side comets lag behind (positive Z) during transition, then return to flush
        const lagAmount = Math.abs(targetX) * 0.8;
        const zOffset = Math.sin(f * Math.PI) * lagAmount; 
        
        head.position.set(x, 0, zOffset);
        
        // Angular Alignment: Heads point along the tangent of the S-curve
        const slopeX = targetX * (6 * f - 6 * f * f);
        const slopeZ = Math.cos(f * Math.PI) * Math.PI * lagAmount;
        
        const vx = slopeX * splitVelFactor;
        const vz = -200 + (slopeZ * splitVelFactor); 
        
        const angle = Math.atan2(vx, -vz);
        head.rotation.y = angle; 

        // Organic Wobble
        const wobbleSpeed = 4.0;
        const wobbleAmount = 0.05;
        head.rotation.z = Math.sin(time * wobbleSpeed + i) * wobbleAmount;
        head.rotation.x = Math.cos(time * wobbleSpeed * 0.7 + i) * wobbleAmount * 0.5;

        // Update Dynamic Ribbon Trail (The Trajectory)
        const history = head.userData.history as THREE.Vector3[];
        const currentWorldPos = new THREE.Vector3();
        head.getWorldPosition(currentWorldPos);
        history.unshift(currentWorldPos);
        if (history.length > MAX_TRAIL_POINTS) history.pop();

        const trailMesh = head.userData.trailMesh as THREE.Mesh;
        const trailGeo = trailMesh.geometry as THREE.BufferGeometry;
        const posAttr = trailGeo.attributes.position as THREE.BufferAttribute;

        for (let j = 0; j < MAX_TRAIL_POINTS; j++) {
          const p = history[Math.min(j, history.length - 1)];
          const nextP = history[Math.min(j + 1, history.length - 1)];
          
          // Calculate ribbon width direction (perpendicular to movement)
          const dir = new THREE.Vector3().subVectors(nextP, p).normalize();
          if (dir.lengthSq() === 0) dir.set(0, 0, 1);
          
          // Use a fixed up vector for consistent ribbon orientation
          const up = new THREE.Vector3(0, 1, 0);
          const side = new THREE.Vector3().crossVectors(dir, up).normalize();
          
          const width = 2.5 * (1.0 - j / MAX_TRAIL_POINTS) * (1.0 + (pulse - 1.0) * 0.5);
          
          posAttr.setXYZ(j * 2, p.x - side.x * width, p.y - side.y * width, p.z - side.z * width);
          posAttr.setXYZ(j * 2 + 1, p.x + side.x * width, p.y + side.y * width, p.z + side.z * width);
        }
        posAttr.needsUpdate = true;

        // Calculate smooth scale and opacity for sub-heads
        const factor = (i === 0) ? 1.0 : splitFactorRef.current;
        const s = pulse * factor;
        head.scale.setScalar(s);
        head.visible = factor > 0.001;
        
        // Audio-Reactive Color Shifting
        const hue = (200 + (midFreqAvg / 255) * 60) / 360; // Shift from cyan to purple/blue
        targetColorRef.current.setHSL(hue, 1.0, 0.5);
        cometColorRef.current.lerp(targetColorRef.current, 0.05);

        // Update Opacity and Color for trail and core
        const trailMat = trailMesh.material as THREE.ShaderMaterial;
        trailMat.uniforms.uOpacity.value = 0.6 * factor;
        trailMat.uniforms.uColor.value.copy(cometColorRef.current);

        head.children.forEach((child) => {
          if (child instanceof THREE.Mesh && child.material) {
            const mat = child.material as THREE.MeshBasicMaterial;
            mat.color.copy(cometColorRef.current);
            if (mat.userData.baseOpacity === undefined) {
              mat.userData.baseOpacity = mat.opacity;
            }
            mat.opacity = mat.userData.baseOpacity * factor;
          }
        });

        // Webbing / Trace Emission: REMOVED to match user diagram (no horizontal lines)
        /*
        if (i !== 0 && splitFactorRef.current > 0.01) {
          if (frameCount.current % 8 === 0) {
            const worldPos = new THREE.Vector3();
            head.getWorldPosition(worldPos);
            emitConnectingRibs(worldPos, time, lowFreqAvg / 255);
          }
        }
        */

        // Internal animations for sub-heads
        if (i !== 0) {
          head.children.forEach((child, ci) => {
            if (ci === 1) child.scale.setScalar(1.2 + Math.sin(time * 5 + i) * 0.3); // Glow
          });
        }
      });

      // Wrap Stars
      const starPositions = stars.geometry.attributes.position.array as Float32Array;
      for (let i = 0; i < starPositions.length; i += 3) {
        if (starPositions[i + 2] > camera.position.z + 500) {
          starPositions[i + 2] -= 20000;
        }
      }
      stars.geometry.attributes.position.needsUpdate = true;

      // Wrap Grid
      if (camera.position.z < gridHelper.position.z - 10000) {
        gridHelper.position.z -= 20000;
      }

      // Pulse
      // (Pulse logic moved into subCometGroups loop)

      // Trajectory Ribs Logic
      if (isPlayingRef.current && !isPaused) {
        const streakInterval = 55; // Slightly denser for better rhythm
        const distSinceLastStreak = Math.abs(cometGroup.position.z - lastStreakZRef.current);
        
        if (distSinceLastStreak > streakInterval || lastStreakZRef.current > 100000) {
          subCometGroups.forEach((head, i) => {
            if (i === 0 || splitFactorRef.current > 0.05) {
              const worldPos = new THREE.Vector3();
              head.getWorldPosition(worldPos);
              emitStreaks(worldPos, time, lowFreqAvg / 255);
            }
          });
          lastStreakZRef.current = cometGroup.position.z;
        }

        const dynamicSpawnInterval = Math.max(25, 100 - (lowFreqAvg / 255) * 80);
        const distSinceLast = Math.abs(cometGroup.position.z - lastSpawnZRef.current);
        
        if (distSinceLast > dynamicSpawnInterval) {
          subCometGroups.forEach((head, i) => {
            if (i === 0 || splitFactorRef.current > 0.05) {
              const worldPos = new THREE.Vector3();
              head.getWorldPosition(worldPos);
              emitRing(worldPos, time, lowFreqAvg / 255, true);
            }
          });
          lastSpawnZRef.current = cometGroup.position.z;
        }
      }
      
      // Cinematic Camera Logic
      if (isCinematicRef.current && isPlayingRef.current && !isPausedRef.current) {
        const orbitRadius = 1200 + Math.sin(time * 0.15) * 400;
        const orbitSpeed = 0.2;
        camera.position.x = cometGroup.position.x + Math.cos(time * orbitSpeed) * orbitRadius;
        camera.position.y = cometGroup.position.y + Math.sin(time * orbitSpeed * 0.4) * 500 + 300;
        camera.position.z = cometGroup.position.z + Math.sin(time * orbitSpeed) * orbitRadius;
        camera.lookAt(cometGroup.position.x, cometGroup.position.y, cometGroup.position.z);
      } else {
        // Camera System Logic
        const camState = cameraStateRef.current;
      
      // Switch camera mode every 6-10 seconds or on intense beats
      const timeSinceLastChange = now - camState.lastModeChange;
      const shouldSwitch = !camState.isFreeLook && (timeSinceLastChange > 8000 || (lowFreqAvg > 220 && timeSinceLastChange > 3000 && Math.random() > 0.98));
      
      if (shouldSwitch && isPlayingRef.current && !isPaused) {
        const nextModeIndex = Math.floor(Math.random() * (cameraModes.length - 1)); // Exclude FreeLook from auto
        camState.mode = cameraModes[nextModeIndex].name;
        camState.lastModeChange = now;
      }

      // Update Orbit Angle
      camState.orbitAngle += camState.orbitSpeed * dt;

      // Determine Target Offset and LookAt based on mode
      const currentMode = cameraModes.find(m => m.name === camState.mode) || cameraModes[0];
      const targetOff = camState.mode === 'FreeLook' 
        ? (currentMode as any).getOffset(0, camState.freeYaw, camState.freePitch, camState.freeDistance)
        : currentMode.getOffset(camState.orbitAngle);
      const targetLook = currentMode.getLookAt();

      // Smoothly interpolate current offset and lookAt
      // Very slow lerp factor for a "heavy", cinematic drifting feel
      const lerpFactor = dt * 0.8; 
      camState.currentOffset.lerp(targetOff, lerpFactor);
      camState.currentLookAt.lerp(targetLook, lerpFactor);

      // Procedural Drifting (Fluid space-drone effect)
      const driftX = Math.sin(time * 0.25) * 20 + Math.cos(time * 0.1) * 10;
      const driftY = Math.cos(time * 0.3) * 15 + Math.sin(time * 0.15) * 5;
      const driftZ = Math.sin(time * 0.2) * 15;
      
      const finalOffset = camState.currentOffset.clone();
      finalOffset.x += driftX;
      finalOffset.y += driftY;
      finalOffset.z += driftZ;

      // Apply to Camera
      camera.position.copy(cometGroup.position).add(finalOffset);
      
      // Dynamic camera shake based on intensity (only for high energy)
      // Reduced intensity for a smoother experience
      const shakeIntensity = Math.max(0, (lowFreqAvg - 200) / 55);
      const shake = shakeIntensity * 1.5;
      if (shake > 0.05) {
        camera.position.x += (Math.random() - 0.5) * shake;
        camera.position.y += (Math.random() - 0.5) * shake;
        camera.position.z += (Math.random() - 0.5) * shake;
      }

      // LookAt target also drifts slightly for a more natural feel
      const lookAtDrift = new THREE.Vector3(
        Math.sin(time * 0.5) * 5,
        Math.cos(time * 0.4) * 5,
        0
      );
      const lookAtPos = cometGroup.position.clone().add(camState.currentLookAt).add(lookAtDrift);
      camera.lookAt(lookAtPos);
      }

      // Emission
      if (analyserRef.current) {
        const threshold = 170;
        const isPulse = !isPausedRef.current && lowFreqAvg > threshold && now - lastBeatTime > 120;

        // --- Single Grand Musical Ring Pulse (Lower Frequency) ---
        if (splitFactorRef.current > 0.1 && isPulse && now - lastGrandRingTimeRef.current > 2000) {
          lastGrandRingTimeRef.current = now;
          const centerPos = new THREE.Vector3(0, 0, 0);
          let minZ = Infinity;
          let count = 0;
          subCometGroups.forEach((head, i) => {
            if (i === 0 || splitFactorRef.current > 0.05) {
              const worldPos = new THREE.Vector3();
              head.getWorldPosition(worldPos);
              centerPos.x += worldPos.x;
              centerPos.y += worldPos.y;
              if (worldPos.z < minZ) minZ = worldPos.z;
              count++;
            }
          });
          if (count > 0) {
            centerPos.x /= count;
            centerPos.y /= count;
            centerPos.z = minZ; // The leading edge in negative Z
            emitGrandRing(centerPos, time, midFreqAvg / 255);
          }
        }

        // Pulse rings only when NOT paused
        if (isPulse) {
          lastBeatTime = now;
          subCometGroups.forEach((head, i) => {
            if (i === 0 || splitFactorRef.current > 0.05) {
              const worldPos = new THREE.Vector3();
              head.getWorldPosition(worldPos);
              emitRing(worldPos, time, lowFreqAvg / 255, true);
            }
          });
        }
        // Regular trail continues if playing
        if (isPlayingRef.current && midFreqAvg > 100 && Math.random() > 0.5) {
          subCometGroups.forEach((head, i) => {
            if (i === 0 || splitFactorRef.current > 0.05) {
              const worldPos = new THREE.Vector3();
              head.getWorldPosition(worldPos);
              emitRing(worldPos, time, midFreqAvg / 255, false);
            }
          });
        }
      }

      material.uniforms.uTime.value = time;
      if (scene.getObjectByName('nebula')) {
        (scene.getObjectByName('nebula') as any).material.uniforms.uTime.value = time;
      }

      // Update state for UI
      if (now - lastUIUpdateRef.current > 100) {
        setSplitFactor(splitFactorRef.current);
        lastUIUpdateRef.current = now;
      }

      renderer.render(scene, camera);

      if (zDisplayRef.current) {
        zDisplayRef.current.textContent = ` | Z: ${Math.floor(cometGroup.position.z)}`;
      }
    };

    animate(0);

    const handleResize = () => {
      camera.aspect = window.innerWidth / window.innerHeight;
      camera.updateProjectionMatrix();
      renderer.setSize(window.innerWidth, window.innerHeight);
    };

    let isDragging = false;
    const handleMouseDown = () => { isDragging = true; };
    const handleMouseUp = () => { isDragging = false; };
    const handleMouseMove = (e: MouseEvent) => {
      if (!isDragging || !cameraStateRef.current.isFreeLook) return;
      cameraStateRef.current.freeYaw -= e.movementX * 0.005;
      cameraStateRef.current.freePitch = Math.max(-Math.PI/2 + 0.1, Math.min(Math.PI/2 - 0.1, cameraStateRef.current.freePitch + e.movementY * 0.005));
    };
    const handleWheel = (e: WheelEvent) => {
      if (!cameraStateRef.current.isFreeLook) return;
      cameraStateRef.current.freeDistance = Math.max(100, Math.min(5000, cameraStateRef.current.freeDistance + e.deltaY * 0.5));
    };

    window.addEventListener('resize', handleResize);
    window.addEventListener('mousedown', handleMouseDown);
    window.addEventListener('mouseup', handleMouseUp);
    window.addEventListener('mousemove', handleMouseMove);
    window.addEventListener('wheel', handleWheel);

    return () => {
      window.removeEventListener('resize', handleResize);
      window.removeEventListener('mousedown', handleMouseDown);
      window.removeEventListener('mouseup', handleMouseUp);
      window.removeEventListener('mousemove', handleMouseMove);
      window.removeEventListener('wheel', handleWheel);
      canvas.removeEventListener('webglcontextlost', handleContextLost);
      
      cancelAnimationFrame(animationFrameRef.current);
      
      if (containerRef.current && renderer.domElement) {
        containerRef.current.removeChild(renderer.domElement);
      }
      
      // Thorough cleanup
      scene.traverse((object: any) => {
        if (object.geometry) object.geometry.dispose();
        if (object.material) {
          if (Array.isArray(object.material)) {
            object.material.forEach((m: any) => m.dispose());
          } else {
            object.material.dispose();
          }
        }
      });
      
      renderer.dispose();
      renderer.forceContextLoss(); // Help browser release resources
      rendererRef.current = null;
    };
  }, []);

  // --- Audio Handlers ---
  const startAudio = async (stream?: MediaStream, directFile?: File) => {
    // Cleanup existing source and analyser to prevent echo/overlapping
    if (sourceRef.current) {
      try {
        if ('stop' in sourceRef.current) (sourceRef.current as AudioBufferSourceNode).stop();
        sourceRef.current.disconnect();
      } catch (e) { /* ignore */ }
    }
    if (analyserRef.current) {
      try {
        analyserRef.current.disconnect();
      } catch (e) { /* ignore */ }
    }

    if (!audioContextRef.current) {
      audioContextRef.current = new (window.AudioContext || (window as any).webkitAudioContext)();
    }
    if (audioContextRef.current.state === 'suspended') await audioContextRef.current.resume();

    const analyser = audioContextRef.current.createAnalyser();
    analyser.fftSize = 256;
    analyser.smoothingTimeConstant = 0.1; // Maximum responsiveness, no visual 'echo'
    analyserRef.current = analyser;

    // Create a gain node for muting/volume control
    const gainNode = audioContextRef.current.createGain();
    gainNode.gain.value = isMutedRef.current ? 0 : 1;
    gainNodeRef.current = gainNode;
    gainNode.connect(audioContextRef.current.destination);

    if (stream) {
      const source = audioContextRef.current.createMediaStreamSource(stream);
      source.connect(analyser);
      // IMPORTANT: Do NOT connect to gainNode/destination for mic to avoid echo/feedback
      sourceRef.current = source;
      audioDataRef.current = new Uint8Array(analyser.frequencyBinCount);
      setIsPlaying(true);
      setShowIntro(false);
      setStatus("MIC ACTIVE");
      lastSpawnZRef.current = 0; 
      lastStreakZRef.current = 9999999; // Force immediate
    } else {
      const fileToProcess = directFile || audioFile;
      if (!fileToProcess) return;

      setStatus("PROCESSING AUDIO...");
      const reader = new FileReader();
      reader.onload = async (e) => {
        try {
          const buffer = await audioContextRef.current!.decodeAudioData(e.target?.result as ArrayBuffer);
          const source = audioContextRef.current!.createBufferSource();
          source.buffer = buffer;
          // Connect source to both analyser and gainNode separately
          source.connect(analyser);
          source.connect(gainNode);
          
          source.start(0);
          sourceRef.current = source;
          audioDataRef.current = new Uint8Array(analyser.frequencyBinCount);
          setIsPlaying(true);
          setShowIntro(false);
          setStatus("MISSION ACTIVE");
          lastSpawnZRef.current = 0; 
          lastStreakZRef.current = 9999999; // Force immediate
        } catch (err) {
          console.error(err);
          setStatus("ERROR DECODING AUDIO");
        }
      };
      reader.readAsArrayBuffer(fileToProcess);
    }
  };

  const togglePlayPause = async () => {
    if (!audioContextRef.current) return;
    if (audioContextRef.current.state === 'running') {
      await audioContextRef.current.suspend();
      setIsPaused(true);
    } else if (audioContextRef.current.state === 'suspended') {
      await audioContextRef.current.resume();
      setIsPaused(false);
    }
  };

  // --- 从 common.jsp 播放列表同步音频 ---
  const startMirrorAudio = async (audioUrl: string) => {
    if (!audioUrl) return;

    // 清理现有的音频源
    if (sourceRef.current) {
      try {
        if ('stop' in sourceRef.current) (sourceRef.current as AudioBufferSourceNode).stop();
        sourceRef.current.disconnect();
      } catch (e) { /* ignore */ }
    }
    if (analyserRef.current) {
      try {
        analyserRef.current.disconnect();
      } catch (e) { /* ignore */ }
    }

    if (!audioContextRef.current) {
      audioContextRef.current = new (window.AudioContext || (window as any).webkitAudioContext)();
    }
    // 暴露 audioContext 供同步脚本使用
    (window as any).stellarAudioContext = audioContextRef.current;

    if (audioContextRef.current.state === 'suspended') {
      await audioContextRef.current.resume();
    }

    const analyser = audioContextRef.current.createAnalyser();
    analyser.fftSize = 256;
    analyser.smoothingTimeConstant = 0.1;
    analyserRef.current = analyser;

    // 创建增益节点
    const gainNode = audioContextRef.current.createGain();
    gainNode.gain.value = 0.5; // 设置音量，让分析器能获取到音频数据
    gainNodeRef.current = gainNode;
    gainNode.connect(audioContextRef.current.destination);

    // 使用镜像音频元素
    const mirrorAudio = (window as any).stellarMirrorAudio;
    if (mirrorAudio) {
      try {
        const source = audioContextRef.current.createMediaElementSource(mirrorAudio);
        source.connect(analyser);
        source.connect(gainNode);
        sourceRef.current = source;
        audioDataRef.current = new Uint8Array(analyser.frequencyBinCount);
        setIsPlaying(true);
        setShowIntro(false);
        setStatus("PLAYLIST SYNC ACTIVE");
        lastSpawnZRef.current = 0;
        lastStreakZRef.current = 9999999;
      } catch (err) {
        console.error('连接镜像音频失败:', err);
        setStatus("SYNC ERROR");
      }
    }
  };

  // 监听来自 stellar-playlist-sync.js 的事件
  useEffect(() => {
    const handleStellarSync = (e: any) => {
      const { type, audioUrl, isPlaying: playlistPlaying, song } = e.detail;
      if (type === 'audioUrlChanged' || type === 'songChanged') {
        if (audioUrl) {
          setSyncStatus({
            connected: true,
            audioUrl: audioUrl,
            songName: song?.name || '未知歌曲'
          });
          startMirrorAudio(audioUrl);
        }
      }
    };

    window.addEventListener('stellarPlaylistSync', handleStellarSync);
    
    // 检查同步连接状态
    const checkSyncStatus = () => {
      if (window.stellarPlaylistSync && window.stellarPlaylistSync.isConnected()) {
        const url = window.stellarPlaylistSync.getAudioUrl();
        if (url && !syncStatus.connected) {
          setSyncStatus(prev => ({ ...prev, connected: true, audioUrl: url }));
        }
      }
    };
    
    const interval = setInterval(checkSyncStatus, 1000);
    
    return () => {
      window.removeEventListener('stellarPlaylistSync', handleStellarSync);
      clearInterval(interval);
    };
  }, []);

  const handleFileUpload = (e: React.ChangeEvent<HTMLInputElement>) => {
    const file = e.target.files?.[0];
    if (file) { 
      setAudioFile(file); 
      setStatus("READY TO LAUNCH"); 
      // Automatically start the system
      startAudio(undefined, file);
    }
  };

  return (
    <div className="relative w-full h-screen bg-[#020205] overflow-hidden font-sans text-white selection:bg-cyan-500/30">
      <div ref={containerRef} className="absolute inset-0 z-0 w-full h-full" />

      {/* Hardware-style Control Panel */}
      {isPlaying && (
        <div className="fixed bottom-8 left-8 right-8 flex justify-between items-end pointer-events-none z-20">
          {/* Left: Status & Audio Info */}
          <div className="bg-black/60 backdrop-blur-xl border border-white/10 p-6 rounded-2xl pointer-events-auto min-w-[280px] shadow-2xl shadow-black/50">
            <div className="flex items-center justify-between mb-6">
              <div className="flex items-center gap-3">
                <div className={`w-2 h-2 rounded-full ${isPlaying ? 'bg-cyan-400 animate-pulse shadow-[0_0_8px_rgba(34,211,238,0.8)]' : 'bg-red-500'}`} />
                <span className="text-[10px] font-mono uppercase tracking-[0.2em] text-white/50">System: {isPlaying ? (isPaused ? 'Suspended' : 'Active') : 'Standby'}</span>
              </div>
              <div className="text-[9px] font-mono text-white/20 uppercase tracking-widest">v2.5.0-TS</div>
            </div>
            
            <div className="space-y-5">
              <div>
                <div className="flex justify-between text-[9px] font-mono text-white/30 uppercase mb-2 tracking-widest">
                  <span>Trajectory Stability</span>
                  <span>{Math.floor((1 - splitFactor * 0.5) * 100)}%</span>
                </div>
                <div className="h-1 bg-white/5 rounded-full overflow-hidden">
                  <motion.div 
                    className="h-full bg-cyan-500/50 shadow-[0_0_10px_rgba(6,182,212,0.3)]"
                    animate={{ width: `${(1 - splitFactor * 0.5) * 100}%` }}
                  />
                </div>
              </div>
              
              <div className="flex gap-3">
                <button 
                  onClick={() => {
                    if (isPlaying) togglePlayPause();
                    else startAudio();
                  }}
                  className={`flex-1 py-3 border transition-all text-[10px] font-mono uppercase tracking-[0.2em] rounded-lg flex items-center justify-center gap-2 ${isPlaying ? 'border-white/10 hover:bg-white/5 text-white/80' : 'border-cyan-500/50 bg-cyan-500/10 text-cyan-400 hover:bg-cyan-500/20'}`}
                >
                  {isPlaying ? (isPaused ? <Play size={12} /> : <Pause size={12} />) : <Zap size={12} />}
                  {isPlaying ? (isPaused ? 'Resume' : 'Suspend') : 'Initialize'}
                </button>
                <button 
                  onClick={() => {
                    isCinematicRef.current = !isCinematicRef.current;
                    setIsCinematic(isCinematicRef.current);
                  }}
                  className={`flex-1 py-3 border transition-all text-[10px] font-mono uppercase tracking-[0.2em] rounded-lg flex items-center justify-center gap-2 ${isCinematic ? 'border-cyan-500/50 bg-cyan-500/10 text-cyan-400 shadow-[inset_0_0_10px_rgba(6,182,212,0.1)]' : 'border-white/10 text-white/40 hover:text-white/60'}`}
                >
                  <Video size={12} />
                  Cinematic
                </button>
              </div>
            </div>
          </div>

          {/* Right: Telemetry */}
          <div className="bg-black/60 backdrop-blur-xl border border-white/10 p-6 rounded-2xl pointer-events-auto text-right font-mono shadow-2xl shadow-black/50 min-w-[240px]">
            <div className="flex justify-between items-start mb-4">
              <div className="text-[9px] text-white/30 uppercase tracking-[0.2em] text-left">Navigation<br/>Telemetry</div>
              <Activity size={14} className="text-cyan-500/50" />
            </div>
            <div className="text-2xl text-white/90 tracking-tighter font-light">
              <span ref={zDisplayRef}>Z: 00000</span>
            </div>
            <div className="mt-6 space-y-2">
              <div className="flex justify-between items-center border-t border-white/5 pt-2">
                <span className="text-[9px] text-white/20 uppercase tracking-widest">Mode</span>
                <span className="text-[10px] text-cyan-400/80 px-2 py-0.5 bg-cyan-500/5 border border-cyan-500/20 rounded uppercase tracking-tighter">Curved Ribbon</span>
              </div>
              <div className="flex justify-between items-center">
                <span className="text-[9px] text-white/20 uppercase tracking-widest">Split</span>
                <span className="text-[10px] text-white/60 tabular-nums">{splitFactor.toFixed(3)}</span>
              </div>
            </div>
          </div>
        </div>
      )}

      {/* Top Controls */}
      {isPlaying && (
        <div className="fixed top-8 left-8 right-8 flex justify-between items-start pointer-events-none z-20">
          <motion.div initial={{ opacity: 0, x: -20 }} animate={{ opacity: 1, x: 0 }}>
            <h1 className="text-2xl font-light tracking-[0.4em] text-white/90 uppercase flex items-center gap-4">
              Meteor
              <span className="w-8 h-px bg-white/20" />
              <span className="text-[9px] font-mono tracking-[0.2em] text-cyan-500/50">Trajectory Visualizer</span>
            </h1>
          </motion.div>

          <div className="flex gap-3 pointer-events-auto">
            <button 
              onClick={() => setIsMuted(!isMuted)}
              className={`p-3 rounded-xl border transition-all flex items-center justify-center ${isMuted ? 'bg-red-500/10 border-red-500/30 text-red-400' : 'bg-black/40 border-white/10 text-white/40 hover:text-white/80'}`}
              title={isMuted ? "Unmute" : "Mute Output"}
            >
              {isMuted ? <VolumeX size={16} /> : <Volume2 size={16} />}
            </button>
            <div className="h-10 w-px bg-white/10 mx-2" />
            <button 
              onClick={() => {
                const cs = cameraStateRef.current;
                cs.isFreeLook = !cs.isFreeLook;
                cs.mode = cs.isFreeLook ? 'FreeLook' : 'Chase';
                cs.lastModeChange = Date.now();
              }}
              className={`p-3 rounded-xl border transition-all flex items-center justify-center ${cameraStateRef.current.isFreeLook ? 'bg-cyan-500/40 border-cyan-400' : 'bg-black/40 border-white/10 text-white/40 hover:text-white/80'}`}
              title="Free Look (Drag Mouse)"
            >
              <MousePointer2 size={16} />
            </button>
            <button 
              onClick={() => setIsSplit(!isSplit)} 
              className={`p-3 rounded-xl border transition-all flex items-center justify-center ${isSplit ? 'bg-cyan-500/40 border-cyan-400' : 'bg-black/40 border-white/10 text-white/40 hover:text-white/80'}`}
              title={isSplit ? "Merge" : "Split"}
            >
              <Zap size={16} className={isSplit ? 'text-cyan-400' : 'text-white/40'} />
            </button>
            <button 
              onClick={async () => {
                try {
                  const stream = await navigator.mediaDevices.getUserMedia({ audio: true });
                  startAudio(stream);
                } catch (err) {
                  console.error("Mic access denied", err);
                  setStatus("MIC ACCESS DENIED");
                }
              }}
              className="px-5 py-2 bg-black/40 backdrop-blur-md border border-white/10 hover:border-cyan-500/50 text-[10px] font-mono uppercase tracking-[0.2em] text-white/60 hover:text-cyan-400 transition-all rounded-xl flex items-center gap-2"
            >
              <Mic size={14} />
              Mic
            </button>
            <label className="px-5 py-2 bg-black/40 backdrop-blur-md border border-white/10 hover:border-cyan-500/50 text-[10px] font-mono uppercase tracking-[0.2em] text-white/60 hover:text-cyan-400 transition-all rounded-xl flex items-center gap-2 cursor-pointer">
              <Music size={14} />
              Load
              <input type="file" accept="audio/*" className="hidden" onChange={handleFileUpload} />
            </label>
          </div>
        </div>
      )}

      {/* Initial Overlay */}
      {!isPlaying && (
        <div className="fixed inset-0 flex items-center justify-center bg-[#020205]/80 backdrop-blur-xl z-50">
          <motion.div 
            initial={{ opacity: 0, scale: 0.95 }}
            animate={{ opacity: 1, scale: 1 }}
            className="text-center max-w-md p-12 border border-white/10 bg-black/40 rounded-[40px] shadow-2xl shadow-cyan-500/10"
          >
            <div className="w-20 h-20 border border-cyan-500/30 rounded-full mx-auto mb-10 flex items-center justify-center relative">
              <div className="absolute inset-0 rounded-full bg-cyan-500/5 animate-pulse" />
              <div className="w-3 h-3 bg-cyan-400 rounded-full animate-ping" />
              <Sparkles className="text-cyan-400/40 absolute" size={40} />
            </div>
            
            <h2 className="text-5xl font-light tracking-[0.4em] text-white mb-6 uppercase">Initialize</h2>
            <p className="text-[10px] font-mono tracking-[0.3em] text-white/40 uppercase mb-6 leading-relaxed">
              Select trajectory data source to begin<br/>visualization sequence
            </p>
            
            {/* 播放列表同步状态 */}
            <div className="mb-8 p-4 rounded-xl border border-white/10 bg-white/5">
              <div className="flex items-center gap-2 mb-2">
                <div className={`w-2 h-2 rounded-full ${syncStatus.connected ? 'bg-green-400 animate-pulse' : 'bg-yellow-400'}`} />
                <span className="text-[10px] font-mono uppercase tracking-widest text-white/60">
                  {syncStatus.connected ? 'Playlist Sync: Connected' : 'Playlist Sync: Waiting...'}
                </span>
              </div>
              {syncStatus.connected && syncStatus.songName && (
                <p className="text-[9px] font-mono text-cyan-400/80 truncate max-w-[250px]">
                  Now Playing: {syncStatus.songName}
                </p>
              )}
              {syncStatus.connected && (
                <p className="text-[8px] font-mono text-white/30 mt-1">
                  Click anywhere to activate visualization
                </p>
              )}
            </div>
            
            <div className="grid grid-cols-2 gap-4 mb-8">
              <button 
                onClick={async () => {
                  try {
                    const stream = await navigator.mediaDevices.getUserMedia({ audio: true });
                    startAudio(stream);
                  } catch (err) {
                    console.error("Mic access denied", err);
                    setStatus("MIC ACCESS DENIED");
                  }
                }}
                className="flex flex-col items-center gap-3 p-6 rounded-2xl border border-white/5 bg-white/5 hover:bg-cyan-500/10 hover:border-cyan-500/30 transition-all group"
              >
                <Mic className="text-white/40 group-hover:text-cyan-400 transition-colors" size={24} />
                <span className="text-[9px] font-mono uppercase tracking-widest text-white/60">Use Mic</span>
              </button>
              
              <label className="flex flex-col items-center gap-3 p-6 rounded-2xl border border-white/5 bg-white/5 hover:bg-cyan-500/10 hover:border-cyan-500/30 transition-all group cursor-pointer">
                <Music className="text-white/40 group-hover:text-cyan-400 transition-colors" size={24} />
                <span className="text-[9px] font-mono uppercase tracking-widest text-white/60">Load File</span>
                <input type="file" accept="audio/*" className="hidden" onChange={handleFileUpload} />
              </label>
            </div>

            {audioFile && (
              <motion.button 
                initial={{ opacity: 0, y: 10 }}
                animate={{ opacity: 1, y: 0 }}
                onClick={() => startAudio()}
                className="w-full group relative px-16 py-5 overflow-hidden rounded-full border border-cyan-500/50 transition-all hover:border-cyan-400"
              >
                <div className="absolute inset-0 bg-cyan-500/20 group-hover:bg-cyan-500/30 transition-all" />
                <span className="relative text-white tracking-[0.4em] uppercase text-[10px] font-mono">Engage: {audioFile.name.slice(0, 15)}...</span>
              </motion.button>
            )}
          </motion.div>
        </div>
      )}
    </div>
  );
}
