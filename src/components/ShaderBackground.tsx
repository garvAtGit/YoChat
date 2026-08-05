"use client";
import { useEffect, useRef } from "react";

const VERT = `
attribute vec2 a_position;
void main() { gl_Position = vec4(a_position, 0, 1); }
`;

const FRAG = `
precision highp float;
uniform float uTime;
uniform vec2  uMouse;
uniform vec2  uResolution;

// Hash helper
float hash(vec2 p) {
  p = fract(p * vec2(127.1, 311.7));
  p += dot(p, p + 45.32);
  return fract(p.x * p.y);
}

// Fractal Brownian Motion
float fbm(vec2 p) {
  float v = 0.0, a = 0.5;
  mat2 rot = mat2(cos(0.5), sin(0.5), -sin(0.5), cos(0.5));
  for (int i = 0; i < 5; i++) {
    v += a * (sin(p.x) * cos(p.y) + sin(p.x * 1.7 + p.y * 0.3));
    p = rot * p * 2.1 + vec2(0.3, 0.7);
    a *= 0.5;
  }
  return v;
}

// Caustic ray from a single drift source
float caustic(vec2 uv, vec2 src, float t, float freq) {
  vec2 d = uv - src;
  float r = length(d);
  float wave = sin(r * freq - t * 1.8) * cos(r * freq * 0.7 + t * 0.9);
  float noise = fbm(uv * 2.0 + t * 0.1 + src);
  wave += noise * 0.3;
  return smoothstep(0.0, 0.6, wave) * smoothstep(0.8, 0.3, r);
}

void main() {
  vec2 uv = gl_FragCoord.xy / uResolution;
  uv.y = 1.0 - uv.y; // flip y

  // Mouse warp — moves the caustic centre
  vec2 mouse = uMouse * 0.5 + 0.5;
  vec2 distort = (uv - mouse) * 0.15;

  float t = uTime * 0.4;

  // 4 drifting wave sources lissajous-style
  vec2 s1 = vec2(sin(t * 0.6) * 0.35 + 0.5, cos(t * 0.4) * 0.35 + 0.5) + distort * 0.5;
  vec2 s2 = vec2(cos(t * 0.5) * 0.30 + 0.55, sin(t * 0.7) * 0.30 + 0.45) + distort * 0.3;
  vec2 s3 = vec2(sin(t * 0.3 + 1.2) * 0.28 + 0.5, cos(t * 0.8) * 0.28 + 0.5) + distort * 0.6;
  vec2 s4 = mouse + distort * 0.2; // mouse is its own wave source

  float c1 = caustic(uv, s1, t, 14.0);
  float c2 = caustic(uv, s2, t * 1.3, 10.0);
  float c3 = caustic(uv, s3, t * 0.9, 18.0);
  float c4 = caustic(uv, s4, t * 1.1, 9.0) * 0.5;

  float combined = c1 + c2 * 0.7 + c3 * 0.5 + c4;

  // Soft Pastel Base
  vec3 base   = vec3(0.925, 0.937, 0.956);   // #ECEFF4 Pale gray-blue
  vec3 peach  = vec3(1.0, 0.819, 0.862);     // #FFD1DC Soft peach pink
  vec3 mint   = vec3(0.886, 0.941, 0.796);   // #E2F0CB Soft mint
  vec3 lavender = vec3(0.780, 0.807, 0.917); // #C7CEEA Soft lavender

  vec3 col = base;

  // We blend the colors using an inverted additive to keep them soft,
  // or use mix() for a watercolor effect.
  col = mix(col, peach, combined * 0.4);
  col = mix(col, mint, c2 * 0.3);
  col = mix(col, lavender, c3 * 0.25);

  // Soft vignette
  float vign = 1.0 - smoothstep(0.4, 1.2, length(uv - 0.5));
  col *= mix(0.9, 1.0, vign); // extremely subtle edge darkening

  gl_FragColor = vec4(col, 1.0);
}
`;

function createShader(gl: WebGLRenderingContext, type: number, src: string) {
  const s = gl.createShader(type)!;
  gl.shaderSource(s, src);
  gl.compileShader(s);
  return s;
}

export default function ShaderBackground() {
  const canvasRef = useRef<HTMLCanvasElement>(null);

  useEffect(() => {
    const canvas = canvasRef.current;
    if (!canvas) return;

    const gl = canvas.getContext("webgl", {
      powerPreference: "high-performance",
      antialias: false,
    });
    if (!gl) return;

    const prog = gl.createProgram()!;
    gl.attachShader(prog, createShader(gl, gl.VERTEX_SHADER, VERT));
    gl.attachShader(prog, createShader(gl, gl.FRAGMENT_SHADER, FRAG));
    gl.linkProgram(prog);
    gl.useProgram(prog);

    // Full-screen quad
    const buf = gl.createBuffer();
    gl.bindBuffer(gl.ARRAY_BUFFER, buf);
    gl.bufferData(
      gl.ARRAY_BUFFER,
      new Float32Array([-1, -1, 1, -1, -1, 1, 1, 1]),
      gl.STATIC_DRAW
    );
    const aPos = gl.getAttribLocation(prog, "a_position");
    gl.enableVertexAttribArray(aPos);
    gl.vertexAttribPointer(aPos, 2, gl.FLOAT, false, 0, 0);

    const uTime = gl.getUniformLocation(prog, "uTime");
    const uMouse = gl.getUniformLocation(prog, "uMouse");
    const uRes = gl.getUniformLocation(prog, "uResolution");

    // Dynamic mouse tracking with smooth lerping
    let targetMouse = { x: 0.5, y: 0.5 };
    let currentMouse = { x: 0.5, y: 0.5 };

    const handlePointerMove = (e: PointerEvent) => {
      targetMouse.x = e.clientX / window.innerWidth;
      targetMouse.y = 1.0 - (e.clientY / window.innerHeight); // Invert y for shader coordinate space
    };
    
    // Normalize scroll coords for mobile dragging could be added here, but pointermove covers touch dragging usually!
    window.addEventListener("pointermove", handlePointerMove);

    const resize = () => {
      canvas.width = window.innerWidth;
      canvas.height = window.innerHeight;
      gl.viewport(0, 0, canvas.width, canvas.height);
    };
    resize();
    window.addEventListener("resize", resize);

    let raf: number;
    const start = performance.now();
    
    // Smooth lerp function
    const lerp = (start: number, end: number, amt: number) => {
      return (1 - amt) * start + amt * end;
    };

    const render = () => {
      const t = (performance.now() - start) / 1000;
      
      // Buttery smooth tracking (approximate exponential easing)
      currentMouse.x = lerp(currentMouse.x, targetMouse.x, 0.03);
      currentMouse.y = lerp(currentMouse.y, targetMouse.y, 0.03);

      gl.uniform1f(uTime, t);
      // Pass coordinates from 0 to 1, centered around 0 in shader is done via uMouse * 0.5 + 0.5 but our shader maps
      // mouse directly via (targetMouse * 2 - 1) into shader inputs. Wait, the shader expects mouse in -1 to 1:
      // In the shader: vec2 mouse = uMouse * 0.5 + 0.5; -> meaning it expects -1 to 1 to scale to 0..1
      // So let's map our 0..1 tracking to -1..1
      const shaderMouseX = currentMouse.x * 2.0 - 1.0;
      const shaderMouseY = currentMouse.y * 2.0 - 1.0;

      gl.uniform2f(uMouse, shaderMouseX, shaderMouseY);
      gl.uniform2f(uRes, canvas.width, canvas.height);
      gl.drawArrays(gl.TRIANGLE_STRIP, 0, 4);
      raf = requestAnimationFrame(render);
    };
    render();

    return () => {
      cancelAnimationFrame(raf);
      window.removeEventListener("resize", resize);
      window.removeEventListener("pointermove", handlePointerMove);
    };
  }, []);

  return (
    <canvas
      ref={canvasRef}
      style={{
        position: "fixed",
        inset: 0,
        width: "100vw",
        height: "100vh",
        zIndex: -2,
        display: "block",
        contain: "layout style paint",
      }}
    />
  );
}
