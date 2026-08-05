"use client";
import { useEffect, useRef, useCallback } from "react";

const AVATAR_VERT = `
attribute vec2 a_position;
void main() { gl_Position = vec4(a_position, 0.0, 1.0); }
`;

const AVATAR_FRAG = `
precision mediump float;
uniform float uTime;
uniform float uSeed;
uniform vec2  uResolution;

float hash(vec2 p) {
  p = fract(p * vec2(127.1 + uSeed * 50.0, 311.7 + uSeed * 30.0));
  p += dot(p, p + 45.32);
  return fract(p.x * p.y);
}

float fbm(vec2 p) {
  float v = 0.0, a = 0.5;
  for (int i = 0; i < 4; i++) {
    v += a * sin(dot(p, vec2(sin(uSeed * 6.28), cos(uSeed * 6.28))) + uTime * (0.5 + uSeed));
    p = p * 2.1 + vec2(0.3 + uSeed, 0.7 - uSeed * 0.3);
    a *= 0.5;
  }
  return v;
}

void main() {
  vec2 uv = gl_FragCoord.xy / uResolution;
  uv = uv * 2.0 - 1.0; // -1 to 1

  float r = length(uv);
  float t = uTime * (0.3 + uSeed * 0.7);

  // Rotate based on seed
  float angle = atan(uv.y, uv.x) + t * (0.4 + uSeed * 0.6);
  float spiralFreq = 3.0 + uSeed * 8.0;
  float spiral = sin(angle * spiralFreq + r * (5.0 + uSeed * 10.0) - t * 2.0);

  // Interference rings
  float rings = sin(r * (12.0 + uSeed * 15.0) - t * (1.5 + uSeed));

  // FBM noise
  float noise = fbm(uv * (1.5 + uSeed * 2.0) + t * 0.15);

  float pattern = mix(spiral, rings, uSeed) * 0.5 + noise * 0.5;
  float intensity = smoothstep(0.0, 0.7, pattern) * smoothstep(1.0, 0.6, r);

  // Color: rose / amber based on seed hue offset
  float hueShift = uSeed;
  vec3 rose   = vec3(1.0,  0.176, 0.478);
  vec3 amber  = vec3(0.784, 0.588, 0.29);
  vec3 magenta= vec3(0.788, 0.0,  0.416);
  vec3 col = mix(mix(rose, amber, hueShift), magenta, pattern * 0.3 + 0.1);
  col *= intensity;

  // dark center
  vec3 bg = vec3(0.102, 0.039, 0.063);
  col = mix(bg, col, intensity * 1.2);

  // circle clip
  float alpha = smoothstep(1.0, 0.92, r);
  gl_FragColor = vec4(col, alpha);
}
`;

function buildProgram(gl: WebGLRenderingContext) {
  const compile = (type: number, src: string) => {
    const s = gl.createShader(type)!;
    gl.shaderSource(s, src);
    gl.compileShader(s);
    return s;
  };
  const prog = gl.createProgram()!;
  gl.attachShader(prog, compile(gl.VERTEX_SHADER, AVATAR_VERT));
  gl.attachShader(prog, compile(gl.FRAGMENT_SHADER, AVATAR_FRAG));
  gl.linkProgram(prog);
  return prog;
}

interface Props {
  username: string;
  size?: number;
}

/** Deterministic seed from username char codes → 0..1 */
function userSeed(name: string) {
  const sum = [...name].reduce((acc, c) => acc + c.charCodeAt(0), 0);
  return (sum % 256) / 256;
}

// Target ~12fps (83ms per frame) to save GPU
const FRAME_INTERVAL = 83;

export default function AvatarCanvas({ username, size = 48 }: Props) {
  const canvasRef = useRef<HTMLCanvasElement>(null);
  const isVisibleRef = useRef(true);

  // IntersectionObserver callback to track visibility
  const observerCallback = useCallback((entries: IntersectionObserverEntry[]) => {
    entries.forEach(entry => {
      isVisibleRef.current = entry.isIntersecting;
    });
  }, []);

  useEffect(() => {
    const canvas = canvasRef.current;
    if (!canvas) return;
    canvas.width  = size;
    canvas.height = size;

    // Set up IntersectionObserver for visibility gating
    const observer = new IntersectionObserver(observerCallback, {
      threshold: 0.1,
    });
    observer.observe(canvas);

    const gl = canvas.getContext("webgl", {
      powerPreference: "high-performance",
      antialias: false,
      alpha: true,
    });
    if (!gl) return;

    gl.enable(gl.BLEND);
    gl.blendFunc(gl.SRC_ALPHA, gl.ONE_MINUS_SRC_ALPHA);

    const prog = buildProgram(gl);
    gl.useProgram(prog);

    const buf = gl.createBuffer();
    gl.bindBuffer(gl.ARRAY_BUFFER, buf);
    gl.bufferData(gl.ARRAY_BUFFER, new Float32Array([-1,-1,1,-1,-1,1,1,1]), gl.STATIC_DRAW);
    const aPos = gl.getAttribLocation(prog, "a_position");
    gl.enableVertexAttribArray(aPos);
    gl.vertexAttribPointer(aPos, 2, gl.FLOAT, false, 0, 0);
    gl.viewport(0, 0, size, size);

    const uTime = gl.getUniformLocation(prog, "uTime");
    const uSeed = gl.getUniformLocation(prog, "uSeed");
    const uRes  = gl.getUniformLocation(prog, "uResolution");
    gl.uniform1f(uSeed, userSeed(username));
    gl.uniform2f(uRes, size, size);

    let raf: number;
    const start = performance.now();
    let lastFrameTime = 0;

    const render = (now: number) => {
      raf = requestAnimationFrame(render);

      // Skip if off-screen or if not enough time has passed (throttle to ~12fps)
      if (!isVisibleRef.current) return;
      if (now - lastFrameTime < FRAME_INTERVAL) return;
      lastFrameTime = now;

      gl.uniform1f(uTime, (now - start) / 1000);
      gl.drawArrays(gl.TRIANGLE_STRIP, 0, 4);
    };
    raf = requestAnimationFrame(render);

    return () => {
      cancelAnimationFrame(raf);
      observer.disconnect();
    };
  }, [username, size, observerCallback]);

  return (
    <canvas
      ref={canvasRef}
      width={size}
      height={size}
      style={{
        borderRadius: "50%",
        border: "1.5px solid rgba(255,133,179,0.35)",
        flexShrink: 0,
        willChange: "transform",
        display: "block",
      }}
    />
  );
}
