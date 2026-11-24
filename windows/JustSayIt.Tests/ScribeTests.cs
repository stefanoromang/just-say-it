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
}
