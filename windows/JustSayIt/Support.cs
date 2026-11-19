// Just Say It – Stefano Roman Gunness · MIT License
using System.Runtime.InteropServices;

namespace JustSayIt;

public static class Support
{
    public static string Report() => $"""
        Just Say It {Updater.Current} · Windows
        OS: {Environment.OSVersion.VersionString}
        Process architecture: {RuntimeInformation.ProcessArchitecture}
        Speech model present: {Controller.Shared.ModelReady}
        Local AI ready: {LocalAI.Ready}
        Languages: {string.Join(", ", Store.Shared.Prefs.SpokenLanguages())}
        Appearance: {Store.Shared.Prefs.Appearance} / {Store.Shared.Prefs.Palette}
        No transcripts, account details, screen content or file paths included.
        Managed-device policies may block unapproved executable files. Ask IT; do not disable protections.
        """;
}
