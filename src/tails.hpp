// Redline Automotive Overhaul 1.0.8 | Copyright (c) 2026 ywsav (Aries). All rights reserved.
// Official author: ywsav. No reuploads, edits for release, or reuse in other mods without permission. See LICENSE.
#include "cars.hpp"
#include <cstdio>
#include <chrono>
#include <cstring>
#include <cstdlib>
#include <vector>
#include <string>
#undef NDEBUG
#include <cassert>
using namespace spool;
static RevSource bank[3],matched[3][2];
static RevSource rst[5];
static void load(RevSource& src,const char* name,const ShiftProfile& profile,bool running=false){
 std::string path=std::string("scripts/EngineToneAudio/")+name+".wav";FILE* f=fopen(path.c_str(),"rb");assert(f);
 int16_t buf[RevSource::count];fseek(f,44,SEEK_SET);int count=fread(buf,2,RevSource::count,f);fclose(f);
#ifdef PILOT
 assert(src.prepare(buf,count,&profile,running));
#else
 assert(src.prepare(buf,count,&profile));
#endif
}
struct Result {int events=0,on=-1,off=-1;float peak=0;};
static Result run(const RevSource &src,int mode,int cabin,int coast,int rpm,int frame,int variant,const char* save=nullptr){
 Mixer m{};m.lv.echo=1;m.lv.inside=.89f;m.lv.volume=.82f;
 m.rev.source=&src;m.suite=0;auto& v=m.in;v.car=src.profile->car;v.running=true;v.brake=coast?0:.65f;v.inside=cabin;v.stage=variant*2;v.redline=8500;v.air=16500;v.aggressive=mode!=2;
 Result r;
 auto fp=save?fopen(save,"wb"):nullptr;if(save)assert(fp);
 for(int t=0;t<(save?3200:1540);++t){
  const int k=t/frame*frame;
  float lift= k>=450 ? 1.24f:1.f;
  if(mode==1||mode==3)lift=1;
  if(mode==4)lift=k>=450?1.24f:1;
  if(mode==5)lift=k>=450&&k<450+frame?1.24f:1;
  if(mode==6)lift=k>=450?1.f+.24f*std::min(1.f,(k-450)/145.f):1.f;
  if(mode==7&&k>=1150)lift=1.51f;
  if(mode==8&&k>=750)lift=1.52f;
  if(mode==17&&k>=683)lift=1.52f;
  if(mode==18&&k>=783)lift=1.52f;
  if(mode==19&&k>=683&&k<683+frame)lift=1.52f;
  if(mode==20&&k>=595&&k<680)lift=1.04f; // dip rebounds to old ratio
  if(mode==21&&k>=450)lift=1.f+.53f*std::min(1.f,(k-450)/325.f);
  if(mode==22&&k>=683)lift=k>=916?1.78f:1.52f;
  if(mode==23&&k>=683)lift=1.52f;
  v.rpm=std::min(8499.f,rpm*lift-.22f*k);v.speed=38.f-.003f*k;
  if(mode==3)v.rpm=std::max(1650.f,rpm-.8f*k);
  if(mode==4)v.speed=38+.005f*k;
  v.gas=((mode==9&&k>520)||mode==10)?.82f:0.f;
  if(mode==11)v.launch=true;
  if(mode==12)v.speed=3.f;
  if(mode==13)v.handbrake=true;
  if(mode==14&&k>520)v.aggressive=false;
  if(mode==23&&k>620)v.aggressive=false;
  if(mode==15&&t==530){m.rev=RevMatch{};m.rev.source=&src;m.room.reset();m.direct.active=false;v.car=0;}
  if(mode==15&&t>=530)v.car=0;
  float lr[96]={};const bool mute=mode==16&&t>=530&&t<1020;v.running=!mute;
  const int prior=m.rev.events;m.renderDevice(lr,48,mute);
  if(m.rev.events>prior){r.events++;if(r.on<0)r.on=t;}
  if(m.rev.lastGain>1e-5f)r.off=t;
  if(mute&&t>530)for(float s:lr)assert(s==0);
  for(float s:lr){assert(std::isfinite(s)&&std::abs(s)<=.45001f);r.peak=std::max(r.peak,std::abs(s));}
  if(fp)fwrite(lr,sizeof(float),96,fp);
 }
 if(fp)fclose(fp);
 return r;
}
int main(int argc,char** argv){
 const char *types[]={"stock","sport","street"};char path[160];
 for(int n=0;n<3;n++){
  sprintf(path,"huracan_%s_out_mid",types[n]);load(bank[n],path,huracanShift);
#ifdef PILOT
  for(int c=0;c<2;c++){
   sprintf(path,"huracan_%s_%s_load",types[n],c?"in":"out");load(matched[n][c],path,huracanShift,true);
   bank[n].running[c]=&matched[n][c];
  }
#endif
 }
 const char* tag=argv[1];
 for(int i=0;i<5;i++){
  sprintf(path,"huracan_rst_%d",TempestaShift::rpmBank[i]);
  load(rst[i],path,huracanShift,true);assert(rst[i].frames==42240);
 }
 bank[2].recorded=rst;
 for(int k:{0,17,22}){
  sprintf(path,"%s_pair_%d.f32",tag,k);
  auto pair=run(bank[2],k,0,0,4000,16,2,path);assert(pair.events==(k==0?1:k==17?2:3));
 }
 for(int n=0;n<3;n++)for(int cabin=0;cabin<=1;cabin++)for(int coast=0;coast<=1;coast++){
  sprintf(path,"%s_%d_%d_%d.f32",tag,n,cabin,coast);auto r=run(bank[n],0,cabin,coast,5400,10,n,path);
  assert(r.events==1&&r.peak>.01);
  if(n==2)printf("street cabin=%d coast=%d active=%d..%d peak %.4f\n",cabin,coast,r.on,r.off,r.peak);
 }
 for(int k=0;k<=16;k++){
  auto r=run(bank[1],k,0,1,4000,10,1);printf("%d:%d ",k,r.events);
 }
 puts("");
 for(int i=0;i<2;i++){
  auto begin=std::chrono::steady_clock::now();
  float sum=0;for(int j=0;j<90;j++)sum+=run(bank[j%3],i?7:1,j%2,j%3==1,4800,16,j%3).peak;
  double dt=std::chrono::duration<double>(std::chrono::steady_clock::now()-begin).count();
  printf("workload %d simulated 138.6 s, %.2f us per 10 ms incl checks %.2f\n",i,dt*1e6/13860,sum);
 }
#ifdef PILOT
 int tested=0,failed=0;
 for(int frame:{5,10,16,24,33})for(int n:{0,1,2})for(int cabin:{0,1})for(int coast:{0,1})for(int rpm:{2200,4000,5350})for(int k:{0,1,2,3,4,5,6,7,9,10,11,12,13,14,15,16}){
  auto r=run(bank[n],k,cabin,coast,rpm,frame,n);
  int want=k==7?2:(k==0||k==6||k==9||k==13||k==14||k==15||k==16);
  if(r.events!=want||(!want&&r.peak>1e-8f)||((k==9||k==14)&&r.off>635)){
   if(failed++<8)printf("FAIL %d frame=%d trim=%d cabin=%d coast=%d rpm=%d got=%d want=%d end=%d\n",k,frame,n,cabin,coast,rpm,r.events,want,r.off);
  }++tested;
 }
 printf("pilot %d runs, %d failures\n",tested,failed);
 if(failed)return 1;
 for(int frame:{5,10,16,24,33,40,50})for(int n:{0,1,2})for(int cabin:{0,1})for(int coast:{0,1})for(int k:{8,17,18,19,20,21,22,23}){
  auto r=run(bank[n],k,cabin,coast,4000,frame,n);
  int want=k==22?3:(k==8||k==17||k==18?2:1);
  if(r.events!=want){
   if(failed++<10)printf("CHAIN FAIL mode %d frame=%d trim=%d cabin=%d coast=%d got=%d want=%d\n",k,frame,n,cabin,coast,r.events,want);
  }++tested;
 }
 printf("combined %d runs, %d failures\n",tested,failed);
 if(failed)return 1;
#endif
 for(auto car:{"demon_sport","c8_street","aventador_street"}){
  static RevSource v;auto& cfg=car[0]=='d'?demonShift:car[0]=='c'?c8Shift:aventadorShift;
  sprintf(path,"%s_out_mid",car);load(v,path,cfg);sprintf(path,"%s_%s.f32",tag,car);
  auto r=run(v,0,0,0,4000,10,2,path);assert(r.events==1);
 }
 return 0;
}
