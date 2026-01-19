<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8">
    <title>Technology Spec - Deepfake Detector</title>
    <link href="https://fonts.googleapis.com/css2?family=JetBrains+Mono:wght@400;700&family=Noto+Sans+KR:wght@300;400;700&display=swap" rel="stylesheet">
    <style>
        /* detect.jsp와 동일한 스타일 공유 */
        body {
            font-family: 'JetBrains Mono', 'Noto Sans KR', monospace;
            background-color: #0d1117; color: #c9d1d9;
            margin: 0; display: flex; flex-direction: column; align-items: center; min-height: 100vh;
        }
        nav {
            width: 100%; background: #161b22; border-bottom: 1px solid #30363d;
            padding: 15px 0; text-align: center; position: fixed; top: 0; z-index: 100;
        }
        nav a {
            color: #8b949e; text-decoration: none; margin: 0 20px; font-size: 16px; font-weight: bold; transition: color 0.3s;
        }
        nav a:hover, nav a.active { color: #58a6ff; text-shadow: 0 0 10px rgba(88, 166, 255, 0.5); }

        .content-container {
            margin-top: 100px; margin-bottom: 50px;
            width: 800px; /* 넓게 사용 */
            text-align: left;
        }
        
        /* 기술 문서 스타일 */
        .tech-card {
            background: #161b22; border: 1px solid #30363d; border-radius: 6px;
            padding: 30px; margin-bottom: 30px;
            box-shadow: 0 0 15px rgba(0,0,0,0.3);
        }
        h2 { color: #58a6ff; border-bottom: 1px solid #30363d; padding-bottom: 10px; margin-top: 0; }
        h3 { color: #d2a8ff; margin-top: 25px; margin-bottom: 10px; font-size: 16px; }
        p, li { color: #c9d1d9; line-height: 1.6; font-size: 14px; }
        ul { padding-left: 20px; }
        li { margin-bottom: 8px; }
        
        .highlight { color: #7ee787; font-weight: bold; } /* 초록색 강조 */
        .spec-tag {
            display: inline-block; background: #238636; color: white;
            padding: 2px 8px; border-radius: 4px; font-size: 12px; margin-right: 5px;
        }
        .code-block {
            background: #0d1117; padding: 15px; border-radius: 6px;
            border: 1px solid #30363d; color: #8b949e; font-family: 'JetBrains Mono', monospace; font-size: 12px;
        }
    </style>
</head>
<body>

    <nav>
        <a href="detect.do">시스템 접속 (SCAN)</a>
        <a href="about.do" class="active">기술 명세서 (ABOUT)</a>
    </nav>

    <div class="content-container">
        
        <div style="text-align:center; margin-bottom:40px;">
            <h1 style="color:#58a6ff; margin-bottom:5px;">CORE TECHNOLOGY SPEC</h1>
            <p style="color:#8b949e; font-size:14px;">심층 신경망 기반 딥페이크 탐지 엔진 아키텍처</p>
        </div>

        <div class="tech-card">
            <h2>01. HARDWARE & RESOURCE</h2>
            
            <h3>물리적 제약 및 전략</h3>
            <ul>
                <li><span class="highlight">GPU 가속:</span> NVIDIA A100-SXM4 (40GB) 기반의 초고속 병렬 연산 처리</li>
                <li><span class="highlight">해상도 최적화:</span> 실험 단계 224px → 최종 학습 <span class="highlight">384px</span> 상향 (정밀 픽셀 분석)</li>
                <li><span class="highlight">메모리 효율:</span> AMP(혼합 정밀도) 적용 및 Gradient Checkpointing 해제로 속도 30% 향상</li>
            </ul>
            <div class="code-block">
                // VRAM 점유 추정치 (Swin-Large)<br>
                > Static: 4.5 GB (Model Weights)<br>
                > Dynamic: 18.0 GB (Batch 16 Activations)<br>
                > Total: ~24.0 GB / 40.0 GB (Stable)
            </div>
        </div>

        <div class="tech-card">
            <h2>02. DATA ENGINEERING</h2>
             
            <h3>공간적 위조 증거 수집 (Spatial Artifacts)</h3>
            <p>영상 내의 시간적 흐름(움직임)을 무시하고, 프레임 단위의 미세한 픽셀 결함에 집중합니다.</p>
            <ul>
                <li><span class="spec-tag">Logic</span> 영상 전체에서 균등 간격으로 10개 프레임 추출 (Bagging)</li>
                <li><span class="spec-tag">Flatten</span> 시계열 정보를 물리적으로 차단하여 독립적 정지 영상으로 취급</li>
                <li><span class="spec-tag">Static Injection</span> 완전 정지 이미지를 25% 강제 주입하여 오판 방지</li>
            </ul>
        </div>

        <div class="tech-card">
            <h2>03. MODEL ARCHITECTURE</h2>
             
            <h3>Backbone: Swin Transformer (Large)</h3>
            <p>VRAM 여유 자원을 활용해 모델 체급을 극대화하여 깊은 레이어의 미세 흔적을 포착합니다.</p>
            
            <h3>Classification Head (Smart Gating)</h3>
            <p>단순 평균이 아닌, 상황에 따라 판단 기준을 바꾸는 <strong>알파(Alpha) 게이팅 시스템</strong>을 적용했습니다.</p>
            <ul>
                <li><span class="highlight">Max Score:</span> 가장 강력한 위조 증거 (결정적 한 방)</li>
                <li><span class="highlight">Mean Score:</span> 전체적인 위조 정황 (평균)</li>
                <li><span class="highlight">Alpha(α):</span> AI가 스스로 산출하는 신뢰도 가중치 (0.0 ~ 1.0)</li>
            </ul>
            <div class="code-block">
                Final Score = (α * Max_Score) + ((1 - α) * Mean_Score)
            </div>
        </div>

        <div class="tech-card">
            <h2>04. INFERENCE PERFORMANCE</h2>
            <h3>초고속 병렬 처리</h3>
            <ul>
                <li><span class="highlight">16 vCPU:</span> 10개 프레임 얼굴 동시 검출로 병목 현상 제거</li>
                <li><span class="highlight">Batch Inference:</span> 비디오 4~8개를 묶어 동시 추론 (Throughput ≥ 3.0 it/s)</li>
                <li><span class="highlight">Fast-Fail:</span> 얼굴 미검출 시 즉시 중립 처리하여 에러 방지</li>
            </ul>
        </div>

        <div style="text-align:center; margin-top:50px; color:#484f58; font-size:12px;">
            SECURE CONNECTION ESTABLISHED<br>
            COPYRIGHT © 2026 CYBER INVESTIGATION UNIT. ALL RIGHTS RESERVED.
        </div>

    </div>

</body>
</html>