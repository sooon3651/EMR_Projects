<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    HttpSession usersession = request.getSession();
    String userName = (String) usersession.getAttribute("userName");
    Boolean isLoggedIn = (Boolean) usersession.getAttribute("isLoggedIn");
%>
<!DOCTYPE html>
<html lang="ko">

<style>
/* 챗봇 윈도우 전체 틀 */
#chatbot-window {
    position: fixed;
    bottom: 90px;
    right: 30px;
    width: 350px;
    height: 500px;
    z-index: 9999;
    display: none;
    flex-direction: column;
    background-color: #fff;
    border-radius: 15px;
    border: 1px solid #ddd;
    overflow: hidden; /* 헤더 둥근 모서리 적용을 위해 넘치는 부분 숨김 */
}

/* [수정됨] 챗봇 헤더: header.css의 .navbar-custom 색상(#333) 적용 */
#chat-header {
    background-color: #333; /* 요청하신 색상 */
    color: white;           /* 글자색 흰색 */
    padding: 15px;
    display: flex;          /* 가로 정렬 */
    justify-content: space-between; /* 양쪽 끝으로 벌리기 (X버튼 오른쪽 끝) */
    align-items: center;    /* 세로 중앙 정렬 */
}

/* 닫기 버튼 (흰색 필터 적용) */
.btn-close-white-custom {
    filter: invert(1) grayscale(100%) brightness(200%); /* 아이콘을 흰색으로 변경 */
}

/* 채팅 내용 영역 */
#chat-body {
    flex: 1;
    padding: 15px;
    overflow-y: auto;
    background-color: #f8f9fa;
    display: flex;
    flex-direction: column;
    gap: 10px;
}

/* 말풍선 스타일 (기존 유지) */
.chat-message {
    padding: 10px 14px;
    border-radius: 15px;
    max-width: 80%;
    word-wrap: break-word;
    font-size: 0.9rem;
    line-height: 1.4;
}
.bot-message {
    background-color: #e9ecef;
    color: #333;
    align-self: flex-start;
    border-bottom-left-radius: 2px;
}
.user-message {
    background-color: #0d6efd;
    color: white;
    align-self: flex-end;
    border-bottom-right-radius: 2px;
}
</style>

<head>
  <meta charset="UTF-8">
  <title>비트CARE+</title>
  <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css">
  <script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>
  
  <link rel="stylesheet" href="CSS/style.css">
  <link rel="stylesheet" href="CSS/header.css">
  
  <script>
      const contextPath = "${pageContext.request.contextPath}";
  </script>
  <script src="js/headerSearch.js"></script>
</head>
<body>

  <nav class="navbar navbar-expand-lg navbar-dark px-3 navbar-custom">
    <div class="container-fluid">
      <a class="navbar-brand d-flex align-items-center" href="main.jsp">
        <img src="images/logo.png" alt="로고" style="height: 40px; margin-right: 5px;">
        <span class="fw-bold">비트CARE+</span>
      </a>
      <div class="collapse navbar-collapse">
        <ul class="navbar-nav me-auto mb-2" style="margin-top: 3px">
          <li class="nav-item"><a class="nav-link" href="main.jsp">Home</a></li>
          <li class="nav-item"><a class="nav-link" href="Nurse.jsp">Nurse</a></li>
          <li class="nav-item"><a class="nav-link" href="Doctor.jsp">Doctor</a></li>
          <li class="nav-item"><a class="nav-link" href="notice.jsp">공지사항</a></li>
        </ul>

        <div class="search-container d-flex me-3 position-relative">
            <input id="headerSearchInput" class="form-control" type="text" placeholder="환자명 또는 ID 검색..." autocomplete="off">
            <div id="search-results"></div>
        </div>

        <div class="d-flex align-items-center">
          <% if (isLoggedIn != null && isLoggedIn) { %>
              <span class="navbar-text me-3 text-white">환영합니다, <%= userName %>님!</span>
              <a href="logout.jsp" class="btn btn-sm btn-outline-light">LogOut</a>
          <% } else { %>
              <a href="Login_Doctor.jsp" class="btn btn-sm btn-outline-light me-2">로그인</a>
              <a href="join.jsp" class="btn btn-sm btn-outline-warning">회원가입</a>
          <% } %>
        </div>
      </div>
    </div>
  </nav>

  <div id="chatbot-window" class="card shadow">
    <div id="chat-header">
        <span class="fw-bold">비트CARE+ 도우미</span>
        <button type="button" class="btn-close btn-close-white-custom" aria-label="Close" onclick="toggleChat()"></button>
    </div>
    
    <div class="card-body" id="chat-body">
        <div class="chat-message bot-message">
            안녕하세요! 궁금한 점을 물어보세요.<br>AI가 답변해 드립니다.
        </div>
    </div>
    
    <div class="card-footer" id="chat-footer">
        <div class="input-group">
            <input type="text" id="chatInput" class="form-control" placeholder="질문을 입력하세요..." onkeypress="checkEnter(event)">
            <button class="btn btn-primary" type="button" id="send-btn" onclick="sendMessage()">전송</button>
        </div>
    </div>
</div>

  <div id="btn-aitutor-open-aiTutor" onclick="toggleChat()">
      <svg stroke="currentColor" fill="none" stroke-width="2" viewBox="0 0 24 24" stroke-linecap="round" stroke-linejoin="round" height="1em" width="1em" xmlns="http://www.w3.org/2000/svg">
          <path stroke="none" d="M0 0h24v24H0z" fill="none"></path>
          <path d="M4 21v-13a3 3 0 0 1 3 -3h10a3 3 0 0 1 3 3v6a3 3 0 0 1 -3 3h-9l-4 4"></path>
          <path d="M9.5 9h.01"></path>
          <path d="M14.5 9h.01"></path>
          <path d="M9.5 13a3.5 3.5 0 0 0 5 0"></path>
      </svg>
  </div>

  <script>

      
      function toggleChat() {
          var chatWindow = document.getElementById("chatbot-window");
          if (chatWindow.style.display === "none" || chatWindow.style.display === "") {
              chatWindow.style.display = "flex";
              $("#chatInput").focus(); // 열릴 때 입력창 포커스
          } else {
              chatWindow.style.display = "none";
          }
      }

   // 1. 엔터키 확인 함수 (독립적으로 존재해야 함)
      function checkEnter(e) {
          if(e.key === 'Enter') sendMessage();
      }

      // 2. 스크롤 이동 함수 (독립적으로 존재해야 함)
      function scrollToBottom() {
          var chatBody = document.getElementById("chat-body");
          chatBody.scrollTop = chatBody.scrollHeight;
      }

      function sendMessage() {
          var input = $("#chatInput");
          var message = input.val().trim();
          
          if(message === "") return;

          // 내 메시지 표시
          $("#chat-body").append('<div class="chat-message user-message">' + message + '</div>');
          input.val(""); 
          scrollToBottom();

          // 서버로 전송 (AJAX)
          $.ajax({
              type: "POST",
              url: "ajax/chatRequest.jsp", // 경로 확인 필요
              data: { "message": message },
              dataType: "json",
              success: function(res) {
                  var botReply = res.response; 
                  if(!botReply) botReply = "응답을 불러올 수 없습니다.";
                  
                  // 줄바꿈 처리
                  botReply = botReply.replace(/\n/g, "<br>");

                  $("#chat-body").append('<div class="chat-message bot-message">' + botReply + '</div>');
                  scrollToBottom();
              },
              error: function(xhr, status, error) {
                  console.error("통신 에러:", error);
                  $("#chat-body").append('<div class="chat-message bot-message text-danger">서버 연결 실패 (app.py 실행 확인)</div>');
                  scrollToBottom();
              }
          });
      }
  </script>