// Redline Automotive Overhaul 1.0.8 | Copyright (c) 2026 ywsav (Aries). All rights reserved.
// Official author: ywsav. No reuploads, edits for release, or reuse in other mods without permission. See LICENSE.
// One worker-owned copy per supported exhaust. PCM is the same signed 48 kHz
// recording the matching Motion bank uses. No file access from either realtime thread.
namespace pairshift {
struct Region { int offset,frames,cycles; float rpm; };
#include "aventador.inc"
#include "rb26_shift4.inc"
#include "gt3rs.inc"
#include "demon.inc"
#include "demonb.inc"
#include "ten.inc"
struct Bank {
    std::vector<int16_t> pcm;
    const Region* regions=nullptr;
    bool fleetCar=false,coastCarry=false;
    int split=0,count=0,insideOffset=0;
    bool load(FILE* f,int profile){
        const bool skyline=profile==1, porsche=profile==2, hemi=profile==3, sash=profile==4;
        if(!f)return false;
        if(profile<0||profile>24){fclose(f);return false;}
        fleetCar=profile>=5;coastCarry=profile>=15 && profile<=24;
        const auto* extra=fleetCar?&fleet::defs[profile-5]:nullptr;
        const unsigned bytes=extra?extra->bytes:sash?demonb::runBytes:hemi?demon::runBytes:porsche?gt3rs::runBytes:skyline?rb26::runBytes:aventador::runBytes;
        const unsigned crc=extra?extra->crc:sash?demonb::runCrc:hemi?demon::runCrc:porsche?gt3rs::runCrc:skyline?rb26::runCrc:aventador::runCrc;
        pcm.resize(bytes/2);
        bool ok=fread(pcm.data(),1,bytes,f)==bytes && fgetc(f)==EOF && !ferror(f);
        fclose(f);
        if(!ok)return false;
        unsigned table[256];
        for(unsigned i=0;i<256;++i){
            unsigned x=i;
            for(int j=0;j<8;++j)x=(x>>1)^((x&1)?0xedb88320u:0u);
            table[i]=x;
        }
        const auto* raw=reinterpret_cast<const unsigned char*>(pcm.data());
        unsigned sum=~0u;
        for(unsigned i=0;i<bytes;++i)sum=table[(sum^raw[i])&255]^(sum>>8);
        if((~sum)!=crc)return false;
        insideOffset=porsche?gt3rs::stride:0;
        regions=extra?extra->regions:sash?demonb::regions:hemi?demon::regions:porsche?gt3rs::regions:skyline?rb26::regions:aventador::regions;
        count=extra?extra->count:sash?int(std::size(demonb::regions)):hemi?int(std::size(demon::regions)):porsche?2+gt3rs::stride:skyline?int(std::size(rb26::regions)):aventador::middle;
        split=extra?extra->split:sash?demonb::split:hemi?demon::split:porsche?gt3rs::split:skyline?rb26::split:aventador::split;
        for(int i=2;i<count;i++){
            auto& r=regions[i];
            if(r.frames<32000||r.offset<0||r.offset+r.frames>int(pcm.size())||r.cycles<=0)return false;
            if(insideOffset){
                const auto& q=regions[insideOffset+i];
                if(q.frames<32000||q.offset<0||q.offset+q.frames>int(pcm.size())||q.cycles<=0||std::abs(q.rpm-r.rpm)>.1f)return false;
            }
            if(i!=2 && i!=split && r.rpm<=regions[i-1].rpm)return false;
        }
        return true;
    }
};
struct Clip {
    const int16_t* data=nullptr;
    int frames=0;
    float pos=0,inv=0;
    void select(const Bank& bank,int i,int end,float rpm,unsigned seed){
        auto* r=bank.regions;
        while(i+1<end && rpm>.5f*(r[i].rpm+r[i+1].rpm))++i;
        data=bank.pcm.data()+r[i].offset; frames=r[i].frames;inv=1.f/r[i].rpm;
        // Start each pull and coast at a complete 720-degree cycle.
        pos=float(seed%r[i].cycles)*(float(frames)/r[i].cycles);
    }
    float read(float rpm){
        int j=int(pos);
        float x=data[j]+(pos-j)*(data[j+1==frames?0:j+1]-data[j]);
        pos+=rpm*inv;
        if(pos>=frames)pos-=frames;
        return x*(1.f/32768.f);
    }
};
struct Voice {
    Clip pull,coast;
    float mix=0;
    void start(const Bank& bank,float rpm,unsigned seed,bool interior=false){
        int base=interior?bank.insideOffset:0;
        pull.select(bank,2+base,bank.split+base,rpm,seed);
        coast.select(bank,bank.split+base,bank.count+base,rpm,seed);
        mix=0;
    }
    float read(float rpm,float u){
        float a=pull.read(rpm),d=coast.read(rpm);
        return (a+(d-a)*u)*(1.f+.68f*u*(1.f-u));
    }
};
}
