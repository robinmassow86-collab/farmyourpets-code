// Kleiner Updater-Installer fuer Farm Your Pets (ersetzt Inno Setup bei lokalen Builds).
// Das Spiel (FarmYourPets.exe) haengt am Ende dieser Datei: [payload][8 Byte Laenge][8 Byte "FYPPAYLD"].
// Installiert nach %LOCALAPPDATA%\Programs\Farm Your Pets (wie das Inno-Setup mit "lowest"-Rechten).
#include <windows.h>
#include <shlobj.h>
#include <stdio.h>
#include <wchar.h>

static int has_arg(const wchar_t *cmd, const wchar_t *a) { return wcsstr(cmd, a) != NULL; }

int WINAPI wWinMain(HINSTANCE h, HINSTANCE p, PWSTR cmd, int show) {
    int silent = has_arg(GetCommandLineW(), L"/SILENT") || has_arg(GetCommandLineW(), L"/VERYSILENT");
    wchar_t self[MAX_PATH];
    GetModuleFileNameW(NULL, self, MAX_PATH);
    HANDLE f = CreateFileW(self, GENERIC_READ, FILE_SHARE_READ, NULL, OPEN_EXISTING, 0, NULL);
    if (f == INVALID_HANDLE_VALUE) return 1;
    LARGE_INTEGER sz; GetFileSizeEx(f, &sz);
    LARGE_INTEGER pos; pos.QuadPart = sz.QuadPart - 16;
    SetFilePointerEx(f, pos, NULL, FILE_BEGIN);
    unsigned long long plen = 0; char magic[9] = {0}; DWORD rd;
    ReadFile(f, &plen, 8, &rd, NULL); ReadFile(f, magic, 8, &rd, NULL);
    if (memcmp(magic, "FYPPAYLD", 8) != 0) { CloseHandle(f); MessageBoxW(NULL, L"Installer beschaedigt.", L"Farm Your Pets", MB_ICONERROR); return 2; }
    wchar_t base[MAX_PATH], dir[MAX_PATH], exe[MAX_PATH], tmp[MAX_PATH];
    if (SHGetFolderPathW(NULL, CSIDL_LOCAL_APPDATA, NULL, 0, base) != S_OK) return 3;
    swprintf(dir, MAX_PATH, L"%ls\\Programs", base); CreateDirectoryW(dir, NULL);
    swprintf(dir, MAX_PATH, L"%ls\\Programs\\Farm Your Pets", base); CreateDirectoryW(dir, NULL);
    swprintf(exe, MAX_PATH, L"%ls\\FarmYourPets.exe", dir);
    swprintf(tmp, MAX_PATH, L"%ls\\FarmYourPets.exe.neu", dir);
    // Daten entpacken
    pos.QuadPart = sz.QuadPart - 16 - (LONGLONG)plen;
    SetFilePointerEx(f, pos, NULL, FILE_BEGIN);
    HANDLE o = CreateFileW(tmp, GENERIC_WRITE, 0, NULL, CREATE_ALWAYS, 0, NULL);
    if (o == INVALID_HANDLE_VALUE) { CloseHandle(f); return 4; }
    static char buf[1 << 20]; unsigned long long left = plen;
    while (left > 0) {
        DWORD chunk = left > sizeof(buf) ? sizeof(buf) : (DWORD)left, w;
        if (!ReadFile(f, buf, chunk, &rd, NULL) || rd == 0) break;
        WriteFile(o, buf, rd, &w, NULL); left -= rd;
    }
    CloseHandle(o); CloseHandle(f);
    // altes Spiel ersetzen (es beendet sich gerade - bis zu 30 s warten)
    int ok = 0;
    for (int i = 0; i < 60 && !ok; i++) {
        ok = MoveFileExW(tmp, exe, MOVEFILE_REPLACE_EXISTING);
        if (!ok) Sleep(500);
    }
    if (!ok) { MessageBoxW(NULL, L"Update konnte nicht installiert werden - bitte das Spiel schliessen und erneut versuchen.", L"Farm Your Pets", MB_ICONERROR); return 5; }
    // Verknuepfung im Startmenue/Desktop gibt es schon vom ersten Installer; Spiel starten
    STARTUPINFOW si; PROCESS_INFORMATION pi; ZeroMemory(&si, sizeof(si)); si.cb = sizeof(si);
    if (!silent) MessageBoxW(NULL, L"Farm Your Pets wurde installiert bzw. aktualisiert.", L"Farm Your Pets", MB_ICONINFORMATION);
    if (CreateProcessW(exe, NULL, NULL, NULL, FALSE, 0, NULL, dir, &si, &pi)) { CloseHandle(pi.hProcess); CloseHandle(pi.hThread); }
    return 0;
}
