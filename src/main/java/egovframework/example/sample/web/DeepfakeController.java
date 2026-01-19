package egovframework.example.sample.web;

import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.multipart.MultipartFile;
import javax.annotation.Resource;
import java.io.BufferedReader;
import java.io.File;
import java.io.InputStreamReader;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import egovframework.example.sample.service.impl.DeepfakeMapper;

@Controller
public class DeepfakeController {

    // 파일이 저장될 경로 (폴더가 없으면 에러나므로 꼭 만들어두세요)
    private static final String UPLOAD_DIR = "C:\\deepfake_upload\\";
    
    // 파이썬 실행 명령어 (윈도우는 보통 "python", 맥/리눅스는 "python3")
    private static final String PYTHON_CMD = "python"; 

    @Resource(name="deepfakeMapper")
    private DeepfakeMapper deepfakeMapper;

    // 1. 메인 스캔 페이지 이동
    @GetMapping(value = "/detect.do")
    public String detectPage() {
        return "sample/detect"; 
    }

    // ★ [추가됨] 2. 기술 명세서(About) 페이지 이동
    @GetMapping(value = "/about.do")
    public String aboutPage() {
        return "sample/about"; 
    }

    // 3. 딥페이크 분석 요청 (AJAX)
    @PostMapping(value = "/detectDeepfake.do")
    @ResponseBody
    public Map<String, Object> detectDeepfake(@RequestParam("file") MultipartFile file) {
        Map<String, Object> result = new HashMap<>();
        
        try {
            if (file == null || file.isEmpty()) return errorResult("파일이 없습니다.");

            // [Step 1] 폴더 확인 및 생성
            File dir = new File(UPLOAD_DIR);
            if (!dir.exists()) dir.mkdirs(); 

            // [Step 2] 파일 저장
            String originalFileName = file.getOriginalFilename();
            String saveFileName = UUID.randomUUID().toString() + "_" + originalFileName;
            String savePath = UPLOAD_DIR + saveFileName;
            File saveFile = new File(savePath);
            file.transferTo(saveFile);
            
            System.out.println(">>> 1. 자바: 파일 저장 완료 (" + savePath + ")");

            // =======================================================
            // ★ [Step 3] 파이썬 스크립트 실행 (ProcessBuilder)
            // =======================================================
            // 가짜 모델(model_predict.py)을 실행해서 랜덤 결과를 받아옵니다.
            List<String> command = new ArrayList<>();
            command.add(PYTHON_CMD); 
            command.add(UPLOAD_DIR + "model_predict.py"); // 실행할 파이썬 파일 경로
            command.add(savePath); // 이미지 경로 전달

            ProcessBuilder pb = new ProcessBuilder(command);
            Process process = pb.start();

            // 파이썬의 출력값 읽기 (예: "REAL,98.5")
            BufferedReader reader = new BufferedReader(new InputStreamReader(process.getInputStream()));
            String line = reader.readLine(); 
            
            System.out.println(">>> 2. 파이썬 응답: " + line);

            // 결과 해석 (콤마로 분리)
            String prediction = "판독불가";
            double confidence = 0.0;
            
            if (line != null && line.contains(",")) {
                String[] parts = line.split(",");
                prediction = parts[0].trim(); // REAL or FAKE
                confidence = Double.parseDouble(parts[1].trim());
            } else {
                // 파이썬 파일이 없거나 에러날 경우 기본값
                prediction = "ERROR";
                confidence = 0.0;
                System.out.println("!!! 파이썬 응답 오류: model_predict.py 파일이 C:\\deepfake_upload\\에 있는지 확인하세요.");
            }
            // =======================================================

            // [Step 4] DB에 기록 (History 테이블)
            Map<String, Object> dbParams = new HashMap<>();
            dbParams.put("fileName", originalFileName);
            dbParams.put("result", prediction);
            dbParams.put("confidence", confidence);
            deepfakeMapper.insertHistory(dbParams);
            
            System.out.println(">>> 3. DB 기록 완료");

            // [Step 5] 웹 화면으로 결과 전송
            result.put("status", "success");
            result.put("fileName", originalFileName);
            result.put("prediction", prediction);
            result.put("confidence", confidence);
            
        } catch (Exception e) {
            e.printStackTrace();
            return errorResult("에러 발생: " + e.getMessage());
        }

        return result;
    }
    
    // 에러 메시지 포장용 헬퍼 함수
    private Map<String, Object> errorResult(String msg) {
        Map<String, Object> res = new HashMap<>();
        res.put("status", "error");
        res.put("message", msg);
        return res;
    }
}