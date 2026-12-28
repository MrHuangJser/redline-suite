// Redline Automotive Overhaul 1.0.9 | Copyright (c) 2026 ywsav (Aries). All rights reserved.
// Official author: ywsav. No reuploads, edits for release, or reuse in other mods without permission. See LICENSE.
#pragma once
#include <atomic>
#include <string_view>
#include <cstring>
namespace suite_volume {
// One atomic target per renderer. The callback owns the ramp, including reversals.
static std::atomic<unsigned> goal{0xAA};
inline int digit(char c){return c=='A'?10:c>='0'&&c<='9'?c-'0':-1;}
inline bool accept(std::string_view v,bool engine){
    if(v.size()>=2 && v.front()=='"' && v.back()=='"')v=v.substr(1,v.size()-2);
    if(v.size()!=(engine?3:2)||v[0]!='G')return false;
    const int a=digit(v[1]),d=engine?digit(v[2]):10;
    if(a<0 || d<0)return false;
    goal.store(unsigned(16*a+d),std::memory_order_relaxed);
    return true;
}
struct Glide {
    float current=1.f, target=1.f, delta=0.f;
    int left=0;
    void apply(float* data,int frames,bool combustion=false){
        const unsigned both=goal.load(std::memory_order_relaxed);
        const float next=float((both>>4)*(combustion?(both&15u):10u))/100.f;
        if(next!=target){
            target=next;
            left=2880; // 60 ms at 48 kHz
            delta=(target-current)/float(left);
        }
        int i=0;
        for(;left && i<frames;i++){
            current+=delta;
            if(!--left)current=target;
            data[i*2]*=current;data[i*2+1]*=current;
        }
        if(current==1.f || i==frames)return;
        if(current==0.f){std::memset(data+2*i,0,(frames-i)*2*sizeof(float));return;}
        for(;i<frames;i++){data[2*i]*=current;data[2*i+1]*=current;}
    }
};
}
