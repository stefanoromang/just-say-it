using JustSayIt;

public class ScribeTests
{
    [Fact]
    public void CleanupRejectsChangedAmounts() => Assert.False(TextBrain.KeepsMeaning("Please send the budget of 8000 euros by Friday.", "Please send the budget of 48000 euros by Friday."));
    [Theory]
    [InlineData("Hi Stefano,\n\nThe report is ready.\n\nBest regards,\nLaura", "say the report is ready", "The report is ready.")]
    [InlineData("Stefano: The report is ready.", "say the report is ready", "The report is ready.")]
    [InlineData("Laura,\n\nPlease send the file by 5.", "tell Laura to send the file by 5", "Please send the file by 5.")]
    [InlineData("The report is ready.\n\nStefano", "say the report is ready", "The report is ready.")]
    [InlineData("Hola Stefano,\nEl informe está listo.\n\nSaludos cordiales,\nLaura", "el informe está listo", "El informe está listo.")]
    [InlineData("Gentile Laura,\nIl rapporto è pronto.\n\nCordiali saluti,\nStefano", "il rapporto è pronto", "Il rapporto è pronto.")]
    [InlineData("Olá Laura,\nO relatório está pronto.\n\nAtenciosamente,\nStefano", "o relatório está pronto", "O relatório está pronto.")]
    [InlineData("Hi Laura,\nPlease send the report.", "Hi Laura, please send the report", "Hi Laura,\nPlease send the report.")]
    [InlineData("Laura will send the report to Stefano.", "Laura will send the report to Stefano", "Laura will send the report to Stefano.")]
    [InlineData("We need 48,000 euros by Friday.\n\nKind regards,\nStefano", "we need 48,000 euros by Friday", "We need 48,000 euros by Friday.")]
    [InlineData("Hi Laura\nThe report is ready.", "tell Laura the report is ready", "The report is ready.")]
    [InlineData("Hello means hola.", "Hello means hola", "Hello means hola.")]
    [InlineData("Stefano, please send the report.", "please send the report", "please send the report.")]
    [InlineData("María: El informe está listo.", "el informe está listo", "El informe está listo.")]
    [InlineData("Paolo — Il rapporto è pronto.", "il rapporto è pronto", "Il rapporto è pronto.")]
    [InlineData("Hello Stefano,\nStefano: The report is ready.", "the report is ready", "The report is ready.")]
    [InlineData("Summary: The report is ready.", "summarize the report status", "Summary: The report is ready.")]
    [InlineData("Laura: The report is ready.", "Laura: The report is ready", "Laura: The report is ready.")]
    [InlineData("Stefano will send the report.", "Stefano will send the report", "Stefano will send the report.")]
    [InlineData("Stefano The report is ready.", "the report is ready", "The report is ready.")]
    [InlineData("Stefano I cannot approve the budget.", "I cannot approve the budget", "I cannot approve the budget.")]
    public void BodyOnlyRespectsDictation(string output, string dictated, string expected) =>
        Assert.Equal(expected, ScribeRules.BodyOnly(output, dictated, "Mail: Laura Bianchi to Stefano Roman Gunness"));

    [Theory]
    [InlineData("I think we should meet on Wednesday at 3 PM.", "um I think we should uh meet on Tuesday no wait Wednesday at 3pm", true)]
    [InlineData("The main contact information includes first name, last name, email and phone number.", "the main point of contact information first name last name email phone number", true)]
    [InlineData("Cuando hice la compra, no me di cuenta de que era una suscripción.", "cuando hice la compra no me percaté de que era una suscripción", true)]
    [InlineData("Should I provide an opinion on this?", "Opinion on this", false)]
    [InlineData("I need to clarify the video content. I want a bullet point that specifies the focus, ensuring the team knows the plan.", "be able to give me a bullet point exactly what type of video do you want", false)]
    [InlineData("Yes, you can unplug it as long as the screen is off and the light is not blinking.", "can I just unplug it", false)]
    [InlineData("Quando ho fatto l'acquisto, non mi sono accorto che era un abbonamento.", "cuando hice la compra no me percaté de que era una suscripción", false)]
    [InlineData("Every single email related to Chase must go to the Finance folder.", "every single email related to", false)]
    [InlineData("Every single email related to Stefano", "every single email related to", false)]
    [InlineData("Laura will send the report on Friday.", "laura will send the report on friday", true)]
    public void DictationOnlyPolishesWhatWasSaid(string output, string said, bool ok) => Assert.Equal(ok, TextBrain.Faithful(output, said));

    [Theory]
    [InlineData("tell Laura the report is ready", "The report is ready")]
    [InlineData("let the team know that the launch moves to Monday", "The launch moves to Monday")]
    [InlineData("dile a Laura que el informe está listo", "El informe está listo")]
    [InlineData("avisa a Paulo que o relatório está pronto", "O relatório está pronto")]
    [InlineData("dì a Marco che il rapporto è pronto", "Il rapporto è pronto")]
    [InlineData("Laura will tell the team tomorrow", "Laura will tell the team tomorrow")]
    [InlineData("tell me", "tell me")]
    [InlineData("I told Laura that we agree", "I told Laura that we agree")]
    public void InstructionWordsAreRemovedBeforeWriting(string said, string expected) => Assert.Equal(expected, ScribeRules.StripInstruction(said));

    [Fact]
    public void EnhancedWritingConnectsButNeverPads()
    {
        Assert.True(TextBrain.Faithful("The report is ready, but we need two more days because Legal hasn't approved the contract. Could you confirm whether Friday works?", "the report is ready but we need two more days because legal has not approved the contract ask whether Friday works", strict: false));
        Assert.False(TextBrain.Faithful("I hope you're doing well. The report is ready. Our team has worked hard on the analysis, the charts and the executive summary, and we are confident it addresses every concern raised during the quarterly review.", "the report is ready", strict: false));
        Assert.True(TextBrain.Faithful("I think we should meet on Wednesday at 3 PM.", "tell Laura um so I think we should uh meet on Tuesday no wait Wednesday at 3pm", strict: false));
        Assert.False(TextBrain.Faithful("The report is ready, but we need two more days because the contract approval is missing.", "dile a Laura que el informe está listo pero necesitamos dos días más porque falta la aprobación del contrato", strict: false));
        Assert.False(Labels.MayAdd(RewriteStyle.Grammar));
        Assert.True(Labels.MayAdd(RewriteStyle.Longer));
    }
}
