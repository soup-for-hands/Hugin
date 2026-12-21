#define UNICODE
#include <windows.h>
#include <wchar.h>

// Kör enbart den medföljande tolken med isolerade sökvägar.
int wmain(void) {
    wchar_t root[32768], python[32768];
    DWORD n = GetModuleFileNameW(NULL, root, 32768);
    if (!n || n >= 32740 || !wcsrchr(root, L'\\')) return 1;
    *wcsrchr(root, L'\\') = 0;
    wcscpy(python, root);
    wcscat(python, L"\\runtime\\python.exe");
    wchar_t args[] = L"python.exe -I -B -X utf8 start.py";
    STARTUPINFOW si = {0};
    si.cb = sizeof(si);
    PROCESS_INFORMATION pi = {0};
    DWORD code = 1;
    if (CreateProcessW(python, args, NULL, NULL, FALSE, 0, NULL, root, &si, &pi)) {
        WaitForSingleObject(pi.hProcess, INFINITE);
        GetExitCodeProcess(pi.hProcess, &code);
        CloseHandle(pi.hThread);
        CloseHandle(pi.hProcess);
    }
    if (code) MessageBoxW(NULL, L"Extract the complete ZIP first. Check local\\error.log for details.", L"Hugin", MB_ICONERROR);
    return (int)code;
}
