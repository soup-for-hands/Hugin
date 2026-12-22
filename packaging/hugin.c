#define UNICODE
#include <windows.h>
#include <shellapi.h>
#include <wchar.h>

static PROCESS_INFORMATION child;
static NOTIFYICONDATAW tray;
static UINT recreate;
static unsigned noticeTicks;
static wchar_t root[32768];
static void signal_file(const wchar_t *path) {
    HANDLE h=CreateFileW(path,GENERIC_WRITE,FILE_SHARE_READ,NULL,CREATE_ALWAYS,FILE_ATTRIBUTE_NORMAL,NULL);
    if(h!=INVALID_HANDLE_VALUE) CloseHandle(h);
}
/* Kort, lokal sammanfattning. Ingen extern IPC eller kodkörning. */
static void check_notice(void) {
    HANDLE f=CreateFileW(L"local\\tray-note",GENERIC_READ,FILE_SHARE_READ,NULL,OPEN_EXISTING,FILE_ATTRIBUTE_NORMAL,NULL);
    if(f==INVALID_HANDLE_VALUE)return;
    wchar_t text[256]={0}; DWORD got=0;
    BOOL ok=ReadFile(f,text,sizeof(text)-sizeof(wchar_t),&got,NULL);
    CloseHandle(f);
    if(!ok||got==0||got%sizeof(wchar_t)){DeleteFileW(L"local\\tray-note");return;}
    NOTIFYICONDATAW notice=tray;
    notice.uFlags=NIF_INFO;
    notice.dwInfoFlags=NIIF_INFO;
    wcscpy(notice.szInfoTitle,L"Hugin");
    wcsncpy(notice.szInfo,text,255);notice.szInfo[255]=0;
    if(Shell_NotifyIconW(NIM_MODIFY,&notice))DeleteFileW(L"local\\tray-note");
}
static LRESULT CALLBACK handle(HWND w,UINT msg,WPARAM wp,LPARAM lp) {
    if(msg==recreate && recreate){Shell_NotifyIconW(NIM_ADD,&tray);return 0;}
    if(msg==WM_APP+1){
        if(lp==WM_LBUTTONUP || lp==NIN_BALLOONUSERCLICK) signal_file(L"local\\activate");
        if(lp==WM_RBUTTONUP){
            POINT p; GetCursorPos(&p);
            HMENU menu=CreatePopupMenu();
            AppendMenuW(menu,MF_STRING,1,L"Open Hugin");
            AppendMenuW(menu,MF_STRING,2,L"Sign in to GitHub");
            AppendMenuW(menu,MF_SEPARATOR,0,NULL);
            AppendMenuW(menu,MF_STRING,3,L"Exit Hugin");
            SetForegroundWindow(w);
            int i=TrackPopupMenu(menu,TPM_RETURNCMD|TPM_RIGHTBUTTON,p.x,p.y,0,w,NULL);
            DestroyMenu(menu);
            if(i==1) signal_file(L"local\\activate");
            if(i==2) ShellExecuteW(w,L"open",L"runtime\\gh.exe",L"auth login --hostname github.com --web --git-protocol https",root,SW_SHOW);
            if(i==3) signal_file(L"local\\quit");
        }
        return 0;
    }
    if(msg==WM_TIMER){
        if(WaitForSingleObject(child.hProcess,0)==WAIT_OBJECT_0)PostQuitMessage(0);
        else if(++noticeTicks>=10){noticeTicks=0;check_notice();}
    }
    if(msg==WM_CLOSE){signal_file(L"local\\quit");return 0;}
    return DefWindowProcW(w,msg,wp,lp);
}
int WINAPI wWinMain(HINSTANCE instance,HINSTANCE prev,LPWSTR cmd,int show){
    DWORD n=GetModuleFileNameW(NULL,root,32768);
    if(!n||n>=32700||!wcsrchr(root,L'\\'))return 1;
    *wcsrchr(root,L'\\')=0;
    if(!SetCurrentDirectoryW(root))return 1;
    CreateDirectoryW(L"local",NULL);
    wchar_t python[32768]; wcscpy(python,root);wcscat(python,L"\\runtime\\python.exe");
    wchar_t args[]=L"python.exe -I -B -X utf8 runtime\\start.py";
    STARTUPINFOW si={0};si.cb=sizeof(si);
    SetEnvironmentVariableW(L"HUGIN_BALLOONS",L"1");
    if(!CreateProcessW(python,args,NULL,NULL,FALSE,CREATE_NO_WINDOW,NULL,root,&si,&child)){
        MessageBoxW(NULL,L"Cannot start runtime\\python.exe. Check the installation and file permissions.",L"Hugin",MB_ICONERROR);return 1;
    }
    WNDCLASSW cls={0};cls.lpfnWndProc=handle;cls.hInstance=instance;cls.lpszClassName=L"HuginTray";
    RegisterClassW(&cls);
    HWND w=CreateWindowW(cls.lpszClassName,L"Hugin",0,0,0,0,0,NULL,NULL,instance,NULL);
    recreate=RegisterWindowMessageW(L"TaskbarCreated");
    tray.cbSize=sizeof(tray);tray.hWnd=w;tray.uID=1;tray.uFlags=NIF_ICON|NIF_TIP|NIF_MESSAGE;
    tray.uCallbackMessage=WM_APP+1;tray.hIcon=LoadIconW(instance,MAKEINTRESOURCEW(1));
    wcscpy(tray.szTip,L"Hugin · Right-click for options");
    if(w && SetTimer(w,1,400,NULL)){
        Shell_NotifyIconW(NIM_ADD,&tray);
        MSG m;while(GetMessageW(&m,NULL,0,0)>0)DispatchMessageW(&m);
        Shell_NotifyIconW(NIM_DELETE,&tray);
    }else WaitForSingleObject(child.hProcess,INFINITE);
    DWORD code=1;GetExitCodeProcess(child.hProcess,&code);
    CloseHandle(child.hProcess);CloseHandle(child.hThread);
    if(code)MessageBoxW(NULL,L"Hugin could not start. Check local\\error.log and folder permissions.",L"Hugin",MB_ICONERROR);
    return (int)code;
}
