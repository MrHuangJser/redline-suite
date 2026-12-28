// Redline Automotive Overhaul 1.0.9 | Copyright (c) 2026 ywsav (Aries). All rights reserved.
// Official author: ywsav. No reuploads, edits for release, or reuse in other mods without permission. See LICENSE.
// EngineTone Motion private preview. Worker owns the bank for one voice lifetime.
// Only bounded reads, arithmetic and a single packet load on the audio callback.
namespace race {
struct Region { int offset,frames,cycles; float rpm; };
#include "regions.inc"
#include "aventador.inc"
#include "rb26.inc"
#include "gt3rs.inc"
#include "demon.inc"
#include "demonb.inc"
#include "motion7.inc"
// Enclosure cues arrive at most every 350 ms. Never query the game on the audio thread.
std::atomic<unsigned> roomRoute{0};
std::atomic<bool> camIdle{false};
std::atomic<bool> glassGap{false};
std::atomic<uint64_t> control{0};
std::atomic<unsigned> ready{0};
std::atomic<int> pan{0};
vise_handle_t tick{};
void VISE_CALL beat(void*,double){
 static DWORD last=0;
 static unsigned previous=0;
 unsigned current=ready.load();
 if(!current){last=0;return;}
 DWORD t=GetTickCount();
 if(current!=previous || !last || DWORD(t-last)>=230){
  last=t;previous=current;
  if(current==9)host.emit_event("enginetone.rst4","true");
  else if(current>=15 && current<=34)host.emit_event("enginetone.rstpair",fleet::keys[current-15]);
  else host.emit_event("enginetone.rstpair",current==10?"10":current==12?"12":current==14?"14":current==13?"13":"11");
 }
}
struct Bank {
 std::vector<short> pcm;
 const Region* bands=regions;
 int split=18,last=34,middle=0,cabinStride=0;
 bool hemi=false;
 float idleExit=1000.f,range=870.f;
 bool load(const std::wstring& path,unsigned kind=9){
  if(kind<9 || kind>34)return false;
  unsigned expected=runBytes,checksum=runCrc;
  hemi=kind==13||kind==14;bands=regions;split=18;last=34;middle=0;cabinStride=0;idleExit=1000.f;range=870.f;
  if(kind>=15){
   const auto& def=fleet::defs[kind-15];
   bands=def.regions;split=def.split;last=def.count-1;expected=def.bytes;checksum=def.crc;
   idleExit=def.idleExit;range=def.range;
  }else if(kind==14){
   bands=demonb::regions;split=demonb::split;last=std::size(demonb::regions)-1;
   expected=demonb::runBytes;checksum=demonb::runCrc;idleExit=815.f;range=750.f;
  }else if(hemi){
   bands=demon::regions;split=demon::split;last=std::size(demon::regions)-1;
   expected=demon::runBytes;checksum=demon::runCrc;idleExit=815.f;range=750.f;
  }else if(kind==10){
   bands=aventador::regions;split=aventador::split;last=std::size(aventador::regions)-1;
   middle=aventador::middle;
   expected=aventador::runBytes;checksum=aventador::runCrc;idleExit=1080.f;range=890.f;
  }else if(kind==11){
   bands=rb26::regions;split=rb26::split;last=std::size(rb26::regions)-1;
   expected=rb26::runBytes;checksum=rb26::runCrc;idleExit=1162.f;range=435.f;
   }else if(kind==12){
   static_assert(std::size(gt3rs::regions)==2+2*gt3rs::stride);
   bands=gt3rs::regions;split=gt3rs::split;
   cabinStride=gt3rs::stride;last=1+cabinStride;
   expected=gt3rs::runBytes;checksum=gt3rs::runCrc;idleExit=990.f;range=1040.f;
  }
  HANDLE f=CreateFileW(path.c_str(),GENERIC_READ,FILE_SHARE_READ,nullptr,OPEN_EXISTING,FILE_ATTRIBUTE_NORMAL,nullptr);
  if(f==INVALID_HANDLE_VALUE)return false;
  DWORD n=0;LARGE_INTEGER size{};
  bool valid=GetFileSizeEx(f,&size)&&size.QuadPart==expected;
  if(valid){pcm.resize(expected/2);valid=ReadFile(f,pcm.data(),expected,&n,nullptr)&&n==expected;}
  CloseHandle(f);
  if(!valid)return false;
  unsigned table[256];
  for(unsigned i=0;i<256;i++){
   unsigned a=i;for(int j=0;j<8;j++)a=(a>>1)^((a&1)?0xedb88320u:0u);table[i]=a;
  }
  unsigned crc=~0u;auto bytes=reinterpret_cast<const unsigned char*>(pcm.data());
  for(unsigned j=0;j<n;j++)crc=table[(crc^bytes[j])&255]^(crc>>8);
  return (~crc)==checksum;
 }
};
struct Voice {
 // One dry tap buffer per active vehicle. Never feed a reflection back into it.
 float roomHistory[2048]{},roomGain=0,roomFilter=0;
 unsigned head=0,validRoom=0;
 double phase=0;
 float rpm=0,load=0,cabin=0,gain=0,lp=0,left=1,right=1;
 int a=2,d=18,mid=0;
 static float blend(float x,float y,float u){
  // Partial coherence from phase-aligned combustion orders.
  return (x+(y-x)*u)*(1.f+.67f*u*(1.f-u));
 }
 float read(const Bank& b,int j)const{
  auto &r=b.bands[j];
  double base=phase-int64_t(phase/r.cycles)*r.cycles;
  double pos=base*(double(r.frames)/r.cycles);
  int i=std::clamp(int(pos),0,r.frames-1);
  auto v=b.pcm.data()+r.offset;
  return (v[i]+(v[i+1==r.frames?0:i+1]-v[i])*float(pos-i))*(1.f/32768.f);
 }
 float runningView(const Bank& b,int i)const{
  if(!b.cabinStride || cabin<=.001f)return read(b,i);
  if(cabin>=.999f)return read(b,i+b.cabinStride);
  return blend(read(b,i),read(b,i+b.cabinStride),cabin);
 }
 float sample(const Bank& b,int &i,int first,int last){
  const auto* regions=b.bands;
  while(i>first && rpm<regions[i].rpm)--i;
  while(i<last && rpm>=regions[i+1].rpm)++i;
  float x=runningView(b,i);
  if(i==last||rpm<=regions[i].rpm)return x;
  float u=(rpm-regions[i].rpm)/(regions[i+1].rpm-regions[i].rpm);
  return blend(x,runningView(b,i+1),u);
 }
 void render(const Bank& b,float* dst,int n,uint64_t msg,DWORD time){
  unsigned p=unsigned(msg);
  bool alive=(p&16383)>=150 && DWORD(time-DWORD(msg>>32))<190;
  if(!alive&&gain<.00001f){*this=Voice{};memset(dst,0,n*2*sizeof(float));return;}
  const unsigned source=roomRoute.load(std::memory_order_relaxed);
  const bool enclosed=alive && source && source==ready.load(std::memory_order_relaxed);
  if(!alive){validRoom=0;roomGain=roomFilter=0;}
  const bool reflect=enclosed || roomGain>.0001f;
  if(!reflect) {validRoom=0;roomGain=roomFilter=0;}
  float target=alive?std::clamp(float(p&16383),650.f,9000.f):rpm;
  if(alive && b.bands==rb26::regions)target=std::max(1162.f,target*.9f);
  float gas=alive?unit(float((p>>14)&127)*.01f):load;
  float inside=alive?float(p>>31):cabin;
  // Blend the open-window perspective gradually without adding a voice.
  if(alive && inside && glassGap.load(std::memory_order_relaxed))inside=.52f;
  // Keep a real shift fast. Smooth only small updates on a held, high-load
  // plateau so the repeated controller steps do not harden into a buzz.
  const bool crest=(b.bands==fleet::zl1)
       && gas>.82f && target>5400.f && rpm>5400.f && fabsf(target-rpm)<310.f;
  const float follow=crest?.00046f:.00086f;
  const bool cts=b.bands==fleet::ctsv;
  const float release=b.hemi?.000268f:b.bands==rb26::regions?.00030f:b.bands==aventador::regions?.00032f:.00036f;
  float level=alive?((p>>21)&1023)*.001f:0;
  float side=inside?0.f:.01f*pan.load();
  const float l=sqrtf(1.f-side),r=sqrtf(1.f+side);
  const int alt=(b.bands==fleet::zl1 && camIdle.load(std::memory_order_relaxed))?b.last+1:0;
  if(!rpm){rpm=target;load=gas;cabin=inside;d=b.split;mid=b.middle;}
  // Track successive controller packets continuously. Never restart on a gear change.
  for(int i=0;i<n;i++){
   rpm+=(target-rpm)*follow;
   load+=(gas-load)*(gas>load?(cts?.00043f:.00059f):release);
   cabin+=(inside-cabin)*.00032f;
   gain+=(level-gain)*(alive?.00088f:.0045f);
   float u=unit((rpm-b.idleExit)/b.range);u=u*u*(3-2*u);
   // Only close the last part of the window less aggressively. Preserve
   // open glass, outside pan, and the dedicated Porsche cabin recordings.
   const float closed=std::max(0.f,cabin-.52f);
   const float shade=.72f*cabin-(b.bands==fleet::urus?0.f:.39583333f*closed);
   float idle=0,y=0;
   if(u<1){
    idle=read(b,alt);
    const float idleView=(b.bands==fleet::ctsv || b.bands==fleet::zl1 ||
       b.bands==fleet::gst || b.bands==fleet::viper )
       ?cabin-.38f*closed:cabin;
    idle+=(read(b,alt+1)-idle)*idleView;
    idle*=.73f+.27f*load;
   }
   if(u>0){
    float x;
    if(b.middle){
     // Crossfade neighboring load layers only, with a dedicated partial-load recording.
     bool high=load>.50f;
     float t=high?unit((load-.50f)/.45f):unit((load-.02f)/.48f);
     t=t*t*(3-2*t);
     float lo=t<1?(high?sample(b,mid,b.middle,b.last):sample(b,d,b.split,b.middle-1)):0;
     float hi=t>0?(high?sample(b,a,2,b.split-1):sample(b,mid,b.middle,b.last)):0;
     x=blend(lo,hi,t)*(.80f+.20f*load);
    }else{
     float t=unit((load-.02f)*1.28f);
     float pull=t>0?sample(b,a,2,b.split-1):0;
     float coast=t<1?sample(b,d,b.split,b.last):0;
     x=blend(coast,pull,t)*(.80f+.20f*load);
    }
    lp+=.163f*(x-lp);
    y=b.cabinStride?x:x+shade*(lp-x);
   }else lp=idle;
   float result=gain*blend(idle,y,u);
   if(reflect){
    roomGain+=((enclosed?1.f:0.f)-roomGain)*.00029f;
    roomFilter+=(result-roomFilter)*.32f;
    roomHistory[head]=roomFilter;
    if(validRoom>=1961){
     float early=.065f*roomHistory[(head-817u)&2047]+.043f*roomHistory[(head-1483u)&2047]
                 +.024f*roomHistory[(head-1961u)&2047];
     result+=roomGain*(1.f-.57f*cabin)*early;
    }else ++validRoom;
    head=(head+1)&2047;
   }
   left+=(l-left)*.00048f;right+=(r-right)*.00048f;
   dst[2*i]=result*left;dst[2*i+1]=result*right;
   phase+=rpm/5760000.;
  }
 }
};
}
