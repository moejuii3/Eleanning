<%@ page contentType="application/json;charset=UTF-8" language="java" %>
<%@ page import="java.sql.*,util.DBConnection" %>
<%
  request.setCharacterEncoding("UTF-8");

  // รองรับทั้ง GET query string และ POST body
  String pUid   = request.getParameter("uid");
  String pQid   = request.getParameter("qid");
  String pScore = request.getParameter("score");
  String pTotal = request.getParameter("total");

  if(session.getAttribute("userId")==null){
    out.print("{\"ok\":false,\"err\":\"not logged in\"}");
    return;
  }

  if(pUid==null||pUid.trim().isEmpty()||
     pQid==null||pQid.trim().isEmpty()||
     pScore==null||pScore.trim().isEmpty()||
     pTotal==null||pTotal.trim().isEmpty()){
    out.print("{\"ok\":false,\"err\":\"missing: uid="+pUid+",qid="+pQid+",score="+pScore+",total="+pTotal+"\"}");
    return;
  }

  try{
    int userId  = Integer.parseInt(pUid.trim());
    int quizId  = Integer.parseInt(pQid.trim());
    int score   = Integer.parseInt(pScore.trim());
    int total   = Integer.parseInt(pTotal.trim());

    // Security: userId ใน session ต้องตรงกับที่ส่งมา
    int sessionUserId = (Integer)session.getAttribute("userId");
    if(userId != sessionUserId){
      out.print("{\"ok\":false,\"err\":\"unauthorized\"}");
      return;
    }

    Connection con = DBConnection.getConnection();
    PreparedStatement ps = con.prepareStatement(
      "INSERT INTO results(user_id,quiz_id,score,total) VALUES(?,?,?,?)");
    ps.setInt(1, userId);
    ps.setInt(2, quizId);
    ps.setInt(3, score);
    ps.setInt(4, total);
    ps.executeUpdate();
    con.close();
    out.print("{\"ok\":true}");

  }catch(NumberFormatException e){
    out.print("{\"ok\":false,\"err\":\"parse error: "+pUid+","+pQid+","+pScore+","+pTotal+"\"}");
  }catch(Exception e){
    String msg=e.getMessage();
    if(msg==null)msg="unknown";
    msg=msg.replace("\"","'");
    out.print("{\"ok\":false,\"err\":\""+msg+"\"}");
  }
%>
