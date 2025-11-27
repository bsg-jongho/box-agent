<!DOCTYPE html>
<html lang="ko">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>AWS BOX Program Chatbot</title>
  <link rel="stylesheet" href="https://cloud.google.com/ai/gen-app-builder/client/css/v1/widget.css">
  <style>
    body {
      font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif;
      margin: 0;
      padding: 20px;
      background-color: #f5f5f5;
    }
    .container {
      max-width: 800px;
      margin: 0 auto;
      text-align: center;
    }
    h1 {
      color: #1a73e8;
      margin-bottom: 10px;
    }
    p {
      color: #5f6368;
      margin-bottom: 30px;
    }
  </style>
</head>
<body>
  <div class="container">
    <h1>AWS BOX Program Chatbot</h1>
    <p>AWS BOX Program에 대해 궁금한 점을 질문해 보세요.</p>
  </div>

  <gen-search-widget
    configid="${configid}"
    triggertitle="Search">
  </gen-search-widget>

  <script src="https://cloud.google.com/ai/gen-app-builder/client/js/v1/widget.js"></script>
</body>
</html>
