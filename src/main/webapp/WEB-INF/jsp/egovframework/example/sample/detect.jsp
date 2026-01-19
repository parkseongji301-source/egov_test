<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8">
    <title>Cyber Investigation Unit - Deepfake Scan</title>
    <link href="https://fonts.googleapis.com/css2?family=JetBrains+Mono:wght@400;700&family=Noto+Sans+KR:wght@300;400;700&display=swap" rel="stylesheet">
    
    <style>
        /* 다크 모드 & 해커 스타일 */
        body {
            font-family: 'JetBrains Mono', 'Noto Sans KR', monospace;
            background-color: #0d1117;
            color: #c9d1d9;
            margin: 0;
            display: flex;
            flex-direction: column; /* 메뉴바 때문에 세로 정렬 */
            align-items: center;
            min-height: 100vh;
        }

        /* ★ 상단 네비게이션 메뉴 */
        nav {
            width: 100%;
            background: #161b22;
            border-bottom: 1px solid #30363d;
            padding: 15px 0;
            text-align: center;
            position: fixed;
            top: 0;
            z-index: 100;
        }
        nav a {
            color: #8b949e;
            text-decoration: none;
            margin: 0 20px;
            font-size: 16px;
            font-weight: bold;
            transition: color 0.3s;
        }
        nav a:hover, nav a.active {
            color: #58a6ff;
            text-shadow: 0 0 10px rgba(88, 166, 255, 0.5);
        }

        .container {
            margin-top: 80px; /* 메뉴바 공간 확보 */
            background: #161b22;
            width: 600px;
            padding: 40px;
            border: 1px solid #30363d;
            border-radius: 6px;
            box-shadow: 0 0 20px rgba(0, 0, 0, 0.5);
            text-align: center;
            position: relative;
            overflow: hidden;
        }

        h1 { color: #58a6ff; margin-bottom: 5px; letter-spacing: 2px; }
        p.subtitle { color: #8b949e; margin-bottom: 30px; font-size: 12px; }

        .upload-box {
            border: 2px dashed #30363d;
            border-radius: 6px;
            padding: 30px 20px;
            background-color: #0d1117;
            cursor: pointer;
            transition: all 0.3s;
            margin-bottom: 20px;
        }
        .upload-box:hover, .upload-box.dragover {
            border-color: #58a6ff;
            background-color: #1f2428;
        }
        .upload-icon { font-size: 32px; color: #58a6ff; margin-bottom: 10px; }
        
        .btn-detect {
            width: 100%;
            padding: 15px;
            background: #238636;
            color: white;
            border: 1px solid rgba(240, 246, 252, 0.1);
            border-radius: 6px;
            font-size: 16px;
            font-weight: bold;
            cursor: pointer;
            transition: background 0.3s;
            font-family: 'JetBrains Mono', 'Noto Sans KR', monospace;
        }
        .btn-detect:hover { background: #2ea043; box-shadow: 0 0 15px rgba(46, 160, 67, 0.4); }

        #loading { display: none; margin-top: 20px; }
        .spinner {
            border: 4px solid #30363d;
            border-top: 4px solid #58a6ff;
            border-radius: 50%;
            width: 40px;
            height: 40px;
            animation: spin 1s linear infinite;
            margin: 0 auto 10px;
        }
        @keyframes spin { 0% { transform: rotate(0deg); } 100% { transform: rotate(360deg); } }

        #result-area { display: none; margin-top: 30px; padding-top: 20px; border-top: 1px solid #30363d; }
        
        .result-badge {
            display: inline-block; padding: 8px 20px; border-radius: 4px;
            font-weight: bold; font-size: 14px; margin-bottom: 10px;
        }
        .real { background-color: rgba(56, 139, 253, 0.15); color: #58a6ff; border: 1px solid #58a6ff; box-shadow: 0 0 10px rgba(88, 166, 255, 0.2); }
        .fake { background-color: rgba(248, 81, 73, 0.15); color: #f85149; border: 1px solid #f85149; box-shadow: 0 0 10px rgba(248, 81, 73, 0.2); }
        
        .score-bar-bg { background: #30363d; height: 10px; border-radius: 5px; margin-top: 10px; overflow: hidden; }
        .score-bar-fill { height: 100%; width: 0%; transition: width 1s ease-in-out; }

        .history-section { margin-top: 40px; border-top: 2px solid #21262d; padding-top: 20px; text-align: left; }
        .history-title { font-size: 14px; font-weight: bold; color: #8b949e; margin-bottom: 15px; }
        table.history-table { width: 100%; border-collapse: collapse; font-size: 13px; }
        table.history-table th { background: #21262d; color: #8b949e; font-weight: 600; padding: 10px; text-align: left; border-bottom: 1px solid #30363d; }
        table.history-table td { padding: 10px; border-bottom: 1px solid #21262d; color: #c9d1d9; }
        
        .badge-mini { padding: 2px 8px; border-radius: 2px; font-size: 11px; font-weight: bold; }
        .bg-green { background: #1f6feb; color: white; }
        .bg-red { background: #da3633; color: white; }

        .scanning-line {
            width: 100%; height: 2px; background: #58a6ff; box-shadow: 0 0 10px #58a6ff;
            position: absolute; top: 0; left: 0; animation: scan 2s infinite linear; display: none; z-index: 10;
        }
        @keyframes scan {
            0% { top: 0; opacity: 0; } 10% { opacity: 1; } 90% { opacity: 1; } 100% { top: 100%; opacity: 0; }
        }
    </style>
</head>
<body>

    <nav>
        <a href="detect.do" class="active">시스템 접속 (SCAN)</a>
        <a href="about.do">기술 명세서 (ABOUT)</a>
    </nav>

    <div class="container">
        <div id="scan-fx" class="scanning-line"></div>

        <h1>시스템 접속 승인</h1>
        <p class="subtitle">DEEPFAKE AUTHENTICATION PROTOCOL v1.0</p>

        <div class="upload-box" id="drop-zone" onclick="document.getElementById('fileInput').click()">
            <div class="upload-icon">📂</div>
            <p id="file-msg" style="color:#8b949e;">[분석할 이미지 파일을 드롭하세요]</p>
            <input type="file" id="fileInput" accept="image/*" style="display: none;" onchange="handleFileSelect(this)">
        </div>

        <button class="btn-detect" onclick="startDetection()">정밀 스캔 시작 (INITIALIZE)</button>

        <div id="loading">
            <div class="spinner"></div>
            <p style="color:#58a6ff;">데이터 패킷 분석 및 추론 중...</p>
        </div>

        <div id="result-area">
            <h3 style="color:#c9d1d9;">분석 완료</h3>
            <span id="badge" class="result-badge real">UNKNOWN</span>
            <h2 id="prediction-text" style="margin: 10px 0;">-</h2>
            <p>신뢰도(CONFIDENCE): <span id="confidence-text" style="color:#58a6ff; font-weight:bold;">0</span>%</p>
            <div class="score-bar-bg">
                <div id="score-bar" class="score-bar-fill"></div>
            </div>
        </div>

        <div class="history-section">
            <div class="history-title">> SYSTEM_LOG (최근 이력)</div>
            <table class="history-table">
                <thead>
                    <tr>
                        <th width="40%">파일명</th>
                        <th width="20%">상태</th>
                        <th width="20%">점수</th>
                        <th width="20%">시간</th>
                    </tr>
                </thead>
                <tbody id="history-list">
                    <tr>
                        <td colspan="4" style="text-align:center; color:#484f58; padding:20px;">
                            _데이터 없음_
                        </td>
                    </tr>
                </tbody>
            </table>
        </div>
    </div>

    <script>
        let selectedFile = null;

        function handleFileSelect(input) {
            if (input.files && input.files[0]) {
                selectedFile = input.files[0];
                document.getElementById('file-msg').innerText = "> 타겟 확인됨: " + selectedFile.name;
                document.getElementById('file-msg').style.color = "#58a6ff";
                document.getElementById('result-area').style.display = 'none';
            }
        }

        const dropZone = document.getElementById('drop-zone');
        dropZone.addEventListener('dragover', (e) => { e.preventDefault(); dropZone.classList.add('dragover'); });
        dropZone.addEventListener('dragleave', (e) => { e.preventDefault(); dropZone.classList.remove('dragover'); });
        dropZone.addEventListener('drop', (e) => {
            e.preventDefault(); dropZone.classList.remove('dragover');
            if (e.dataTransfer.files && e.dataTransfer.files[0]) {
                document.getElementById('fileInput').files = e.dataTransfer.files;
                handleFileSelect(document.getElementById('fileInput'));
            }
        });

        function startDetection() {
            if (!selectedFile) {
                alert("접근 거부: 분석할 파일이 선택되지 않았습니다.");
                return;
            }
            document.getElementById('scan-fx').style.display = 'block';
            document.getElementById('loading').style.display = 'block';
            document.getElementById('result-area').style.display = 'none';
            
            let formData = new FormData();
            formData.append("file", selectedFile);

            fetch('detectDeepfake.do', { method: 'POST', body: formData })
            .then(response => response.json())
            .then(data => {
                setTimeout(() => {
                    showResult(data);
                    addToHistory(data);
                    document.getElementById('scan-fx').style.display = 'none';
                }, 1500);
            })
            .catch(error => {
                console.error('Error:', error);
                alert("시스템 오류: 서버 연결 실패");
                document.getElementById('loading').style.display = 'none';
                document.getElementById('scan-fx').style.display = 'none';
            });
        }

        function showResult(data) {
            document.getElementById('loading').style.display = 'none';
            document.getElementById('result-area').style.display = 'block';
            const isReal = data.prediction.includes("REAL");
            const badge = document.getElementById('badge');
            const bar = document.getElementById('score-bar');

            document.getElementById('prediction-text').innerText = isReal ? "검증됨: 진짜(REAL)" : "경고: 위조됨(FAKE)";
            document.getElementById('confidence-text').innerText = data.confidence;
            
            if(isReal) {
                badge.className = "result-badge real"; badge.innerText = "ACCESS GRANTED";
                bar.style.width = data.confidence + "%"; bar.style.background = "#58a6ff";
            } else {
                badge.className = "result-badge fake"; badge.innerText = "THREAT DETECTED";
                bar.style.width = data.confidence + "%"; bar.style.background = "#f85149";
            }
        }

        function addToHistory(data) {
            const list = document.getElementById('history-list');
            if(list.innerText.includes("_데이터 없음_")) list.innerHTML = "";
            const isReal = data.prediction.includes("REAL");
            const badgeClass = isReal ? "bg-green" : "bg-red";
            const badgeText = isReal ? "REAL" : "FAKE";
            const now = new Date();
            const timeString = now.getHours() + ":" + String(now.getMinutes()).padStart(2, '0');

            const newRow = `<tr><td>${data.fileName}</td><td><span class="badge-mini ${badgeClass}">${badgeText}</span></td><td style="color:#c9d1d9">${data.confidence}%</td><td style="color:#6e7681;">${timeString}</td></tr>`;
            list.insertAdjacentHTML('afterbegin', newRow);
        }
    </script>
</body>
</html>