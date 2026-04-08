<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    // 获取用户 ID
    String uid = request.getParameter("uid");
    if (uid == null) {
        // 尝试从 session 获取
        uid = (String) session.getAttribute("userId");
    }
    
    // 如果没有用户 ID，重定向到登录页
    if (uid == null) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }
    
    // 检查用户是否完成 onboarding（从 session 或数据库检查）
    Boolean onboardingCompleted = (Boolean) session.getAttribute("onboardingCompleted_" + uid);
    
    // 如果是第一次访问，设置为 null，会重定向到 onboarding
    if (onboardingCompleted == null) {
        // 这里可以调用 API 检查 Redis 中的状态
        // 简单起见，我们先检查 session，如果没有就跳转到 onboarding
        response.sendRedirect(request.getContextPath() + "/onboarding.jsp?uid=" + uid);
        return;
    }
    
    // 如果已完成 onboarding，继续加载 index.jsp
%>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>音乐网站</title>
    <!-- 你的其他 head 内容 -->
</head>
<body>
    <!-- index.jsp 的原有内容 -->
    <jsp:include page="/WEB-INF/views/index-content.jsp" />
</body>
</html>
