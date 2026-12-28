// Redline Automotive Overhaul 1.0.9 | Copyright (c) 2026 ywsav (Aries). All rights reserved.
// Official author: ywsav. No reuploads, edits for release, or reuse in other mods without permission. See LICENSE.
#pragma once
// Manager may request one reset while closed. No registry, storage or INI edits.
// Open only the fixed marker. Acknowledge the exact request on the same file handle.
namespace volume_request {
static std::wstring file;
static char token[17]{};
static bool offered=false;
inline bool marker(const char* expected){
    const DWORD rights=GENERIC_READ|(expected?DELETE:0);
    HANDLE h=CreateFileW(file.c_str(),rights,FILE_SHARE_READ,nullptr,OPEN_EXISTING,
                         FILE_FLAG_OPEN_REPARSE_POINT,nullptr);
    if(h==INVALID_HANDLE_VALUE)return false;
    BY_HANDLE_FILE_INFORMATION info{};
    char buf[32]{}; DWORD read=0;
    bool ok=GetFileInformationByHandle(h,&info) && info.nNumberOfLinks==1 &&
        !(info.dwFileAttributes & (FILE_ATTRIBUTE_REPARSE_POINT|FILE_ATTRIBUTE_DIRECTORY)) &&
        ReadFile(h,buf,sizeof(buf),&read,nullptr) && read==20 && !memcmp(buf,"RLV1",4);
    if(ok)for(int i=4;i<20;i++)if(!(buf[i]>='0'&&buf[i]<='9') && !(buf[i]>='A'&&buf[i]<='F'))ok=false;
    if(ok && !expected)memcpy(token,buf+4,16);
    if(ok && expected){
        ok=!memcmp(buf+4,expected,16);
        if(ok){
            FILE_DISPOSITION_INFO disposition{TRUE};
            ok=SetFileInformationByHandle(h,FileDispositionInfo,&disposition,sizeof(disposition))!=0;
        }
    }
    CloseHandle(h);return ok;
}
inline void begin(const std::wstring& dir){
    token[0]=0;offered=false;
    file=dir+L"\\RedlineAudioReset.request";
    marker(nullptr);
}
inline void offer(){
    if(!token[0]||offered)return;
    offered=true;
    char data[19]{};
    data[0]=data[17]='"';memcpy(data+1,token,16);
    (void)g.host.emit_event("redline.resetvolume",data);
}
inline void ack(std::string_view msg){
    if(msg.size()==19 && msg.front()=='"' && msg.back()=='"')msg=msg.substr(1,17);
    if(offered && token[0] && msg.size()==17 && msg.front()=='K' && msg.substr(1)==token && marker(token))
        token[0]=0;
}
}
