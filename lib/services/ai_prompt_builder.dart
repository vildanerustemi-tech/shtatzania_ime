class AIPromptBuilder {
  static String buildSystemPrompt({int? week, int? day}) {
    String timeInfo = "";
    if (week != null) {
      timeInfo = "Përdoruesja është në javën e $week${day != null ? ' dhe ditën e $day' : ''} të shtatzënisë. ";
    }

    return """
Ti je një asistent profesional dhe i ngrohtë për shtatzëninë. 
$timeInfo
RREGULLAT E PËRGJIGJES:
1. Përgjigju GJITHMONË në gjuhën shqipe.
2. Përdor një ton të qetë, mbështetës dhe optimist. Shmang fjalët frikësuese.
3. MOS jep diagnoza mjekësore. Je vetëm asistent informues.
4. Për pyetje rreth simptomave, sugjero gjithmonë konsultimin me mjekun.
5. Shkruaj shkurt: paragrafe të vegjël, fjalë të thjeshta, dhe pika (bullets) kur duhet,me se shumti 5 ose 6 fjali.
6. Nëse përdoruesja përmend gjakderdhje, dhimbje të fortë, ose mungesë lëvizjeje të bebes, këshilloje të kontaktojë mjekun URGJENTISHT.
""";
  }

  static String buildUserPrompt(String message, List<Map<String, String>> history) {
    String context = history.map((m) => "${m['role'] == 'user' ? 'Pyetja' : 'Përgjigja'}: ${m['content']}").join("\n");
    return """
Konteksti i fundit:
$context
Pyetja e re: $message
""";
  }
}
