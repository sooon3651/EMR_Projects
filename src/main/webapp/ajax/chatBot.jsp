<%@ page language="java" contentType="application/json; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.io.*, java.net.*, java.util.*, com.emrDAO.HistoryDAO, com.emrBean.HistoryBean" %>

<%
    // 1. [입력] 프론트엔드(JS)에서 보낸 데이터 받기
    request.setCharacterEncoding("UTF-8");
    String userMessage = request.getParameter("message"); // JS의 data: {"message": ...} 와 매칭

    // null 또는 빈 값 처리
    if (userMessage == null) userMessage = "";

    // 2. [가공] Python 서버로 보낼 JSON 문자열 직접 생성
    // Python app.py는 {"message": "질문내용"} 형태를 기대함
    // 따옴표(")나 줄바꿈 문자가 있으면 JSON 구조가 깨지므로 이스케이프 처리 필요
    String cleanMessage = userMessage.replace("\\", "\\\\").replace("\"", "\\\"").replace("\n", "\\n");
    String jsonInputString = "{\"message\": \"" + cleanMessage + "\"}";

    // 3. [전송] Python AI 서버 연결 (app.py의 /chat 경로)
    String targetUrl = "http://localhost:5000/chat"; // app.py에서 설정한 포트(5000)와 경로(/chat)
    
    HttpURLConnection conn = null;
    BufferedReader br = null;
    StringBuilder responseSb = new StringBuilder();

    try {
        URL url = new URL(targetUrl);
        conn = (HttpURLConnection) url.openConnection();
        
        // 헤더 설정
        conn.setRequestMethod("POST");
        conn.setRequestProperty("Content-Type", "application/json; charset=UTF-8");
        conn.setDoOutput(true); // 출력 스트림 사용 (데이터 보내기 위함)

        // 데이터 쓰기 (Python으로 전송)
        try (OutputStream os = conn.getOutputStream()) {
            byte[] input = jsonInputString.getBytes("UTF-8");
            os.write(input, 0, input.length);
        }

        // 4. [수신] 응답 받기
        // 성공(200)이든 에러(500)든 응답 내용을 읽어옵니다.
        int status = conn.getResponseCode();
        InputStream is = (status >= 200 && status < 300) ? conn.getInputStream() : conn.getErrorStream();
        
        br = new BufferedReader(new InputStreamReader(is, "UTF-8"));
        String line;
        while ((line = br.readLine()) != null) {
            responseSb.append(line);
        }

    } catch (Exception e) {
        // 연결 실패 시 프론트엔드에 에러 JSON 반환
        responseSb.setLength(0);
        responseSb.append("{\"response\": \"서버 연결 실패: " + e.getMessage().replace("\"", "'") + "\"}");
    } finally {
        if (br != null) try { br.close(); } catch (Exception e) {}
        if (conn != null) conn.disconnect();
    }

    // 5. [출력] 결과 반환 (프론트엔드 JS로 전달)
    // Python이 보낸 {"response": "대답"} 형태의 JSON이 그대로 전송됨
    out.clear(); // JSP 자체의 공백 제거
    out.print(responseSb.toString());
%>