#define UNICODE
#define _UNICODE
#undef _WIN32_WINNT
#define _WIN32_WINNT 0x0A00
#include <windows.h>
#include <wchar.h>

static HWND host, card, target;
static BOOL editing, pinned, bound;
static POINT offset={32,48}, grip;
static HFONT font;
static const WCHAR *status=L"";

static BOOL game(HWND w){
    DWORD id=0, size=1024;
    WCHAR path[1024];
    GetWindowThreadProcessId(w,&id);
    HANDLE p=OpenProcess(PROCESS_QUERY_LIMITED_INFORMATION,FALSE,id);
    if(!p) return FALSE;
    BOOL ok=QueryFullProcessImageNameW(p,0,path,&size);
    CloseHandle(p);
    if(!ok) return FALSE;
    WCHAR *name=wcsrchr(path,L'\\');
    return name && (!_wcsicmp(name,L"\\Wow.exe") || !_wcsicmp(name,L"\\WowClassic.exe")
        || !_wcsicmp(name,L"\\WowForever.exe"));
}

static void sync_card(void){
    HWND w=GetForegroundWindow();
    if(!w || w==card || IsIconic(w) || (w!=host && w!=target && !game(w))) w=NULL;
    if(w!=target){
        editing=FALSE;
        if(GetCapture()==card) ReleaseCapture();
        if(bound) UnregisterHotKey(host,1);
        target=w;
        bound=w && RegisterHotKey(host,1,MOD_ALT|MOD_NOREPEAT,'H');
        status=!w ? L"Waiting for WoW or this window" :
            bound ? L"Alt+H   /   Show or hide the market card" : L"Alt+H is unavailable";
        InvalidateRect(host,NULL,TRUE);
    }
    RECT r;
    if(!bound || (!editing && !pinned) || !GetClientRect(w,&r) || r.right<320 || r.bottom<112){
        if(IsWindowVisible(card)) ShowWindow(card,SW_HIDE);
        return;
    }
    LONG_PTR style=WS_EX_NOACTIVATE|WS_EX_LAYERED|WS_EX_TOOLWINDOW|WS_EX_TOPMOST;
    if(!editing) style|=WS_EX_TRANSPARENT;
    if(GetWindowLongPtrW(card,GWL_EXSTYLE)!=style){
        SetWindowLongPtrW(card,GWL_EXSTYLE,style);
        InvalidateRect(card,NULL,TRUE);
    }
    POINT pos={min(max(0,offset.x),r.right-320),min(max(0,offset.y),r.bottom-112)};
    ClientToScreen(w,&pos);
    RECT old;
    GetWindowRect(card,&old);
    if(!IsWindowVisible(card)||old.left!=pos.x||old.top!=pos.y)
        SetWindowPos(card,HWND_TOPMOST,pos.x,pos.y,320,112,SWP_NOACTIVATE|SWP_SHOWWINDOW);
}

static void line(HDC dc,int x,int y,COLORREF color,const WCHAR *s){
    SetTextColor(dc,color);
    TextOutW(dc,x,y,s,lstrlenW(s));
}
static LRESULT CALLBACK proc(HWND w,UINT msg,WPARAM wp,LPARAM lp){
    switch(msg){
    case WM_TIMER: sync_card(); return 0;
    case WM_HOTKEY:
        if(bound && GetForegroundWindow()==target){
            editing=!editing;
            if(!editing && GetCapture()==card) ReleaseCapture();
            sync_card();
        }
        return 0;
    case WM_MOUSEACTIVATE: if(w==card) return MA_NOACTIVATE; break;
    case WM_LBUTTONDOWN:
        if(w==card && editing){
            if(LOWORD(lp)>=230 && HIWORD(lp)<44){
                pinned=!pinned;
                InvalidateRect(card,NULL,TRUE);
            }else{
                grip=(POINT){LOWORD(lp),HIWORD(lp)};
                SetCapture(card);
            }
        }else if(w==host) SetWindowTextW(host,L"Hugin   /   Click reached the test window");
        return 0;
    case WM_MOUSEMOVE:
        if(w==card && GetCapture()==card && target && editing){
            POINT p;
            GetCursorPos(&p);
            ScreenToClient(target,&p);
            offset=(POINT){p.x-grip.x,p.y-grip.y};
            sync_card();
        }
        return 0;
    case WM_LBUTTONUP: if(GetCapture()==card) ReleaseCapture(); return 0;
    case WM_PAINT:{
        PAINTSTRUCT ps;
        HDC dc=BeginPaint(w,&ps);
        SelectObject(dc,font);
        SetBkMode(dc,TRANSPARENT);
        COLORREF gold=RGB(230,190,118),white=RGB(249,242,225),muted=RGB(159,180,180);
        if(w==card){
            line(dc,16,12,gold,L"HUGIN    /    MARKET");
            line(dc,240,12,gold,editing?(pinned?L"Unpin":L"Pin"):L"Pinned");
            line(dc,16,44,white,L"Copper Bar                 12s 40c");
            line(dc,16,78,muted,editing?L"Sample price   /   Drag to move":L"Sample price   /   Alt+H to edit");
        }else{
            line(dc,24,20,gold,L"H U G I N     /     OVERLAY LAB");
            line(dc,24,194,white,status);
            line(dc,24,230,muted,L"Pin, close with Alt+H, then click through the card.");
            line(dc,24,260,muted,L"Watch the title bar. Close this window to exit.");
        }
        EndPaint(w,&ps);
        return 0;
    }
    case WM_DESTROY:
        if(w==host){
            KillTimer(host,1);
            if(bound) UnregisterHotKey(host,1);
            DestroyWindow(card);
            PostQuitMessage(0);
        }
        return 0;
    }
    return DefWindowProcW(w,msg,wp,lp);
}

int WINAPI WinMain(HINSTANCE inst,HINSTANCE prev,LPSTR args,int show){
    SetProcessDpiAwarenessContext(DPI_AWARENESS_CONTEXT_PER_MONITOR_AWARE_V2);
    font=CreateFontW(-18,0,0,0,FW_MEDIUM,0,0,0,DEFAULT_CHARSET,0,0,0,0,L"Segoe UI");
    WNDCLASSW cls={.hInstance=inst,.lpfnWndProc=proc,.lpszClassName=L"HuginLab",
        .hCursor=LoadCursor(NULL,IDC_ARROW),.hbrBackground=CreateSolidBrush(RGB(16,21,26))};
    if(!RegisterClassW(&cls)) return 1;
    cls.lpszClassName=L"HuginMarketCard";
    cls.hbrBackground=CreateSolidBrush(RGB(37,44,49));
    if(!RegisterClassW(&cls)) return 1;
    host=CreateWindowW(L"HuginLab",L"Hugin   /   Native overlay test",WS_OVERLAPPEDWINDOW,
        CW_USEDEFAULT,0,580,380,NULL,NULL,inst,NULL);
    card=CreateWindowExW(WS_EX_LAYERED|WS_EX_TOPMOST|WS_EX_TOOLWINDOW|WS_EX_NOACTIVATE,
        cls.lpszClassName,L"",WS_POPUP,0,0,320,112,NULL,NULL,inst,NULL);
    if(!host||!card||!SetLayeredWindowAttributes(card,0,245,LWA_ALPHA)) return 1;
    ShowWindow(host,show);
    if(!SetTimer(host,1,50,NULL)) return 1;
    MSG m;
    while(GetMessageW(&m,NULL,0,0)>0){TranslateMessage(&m);DispatchMessageW(&m);}
    DeleteObject(font);
    return 0;
}
