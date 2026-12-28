// Redline Automotive Overhaul 1.0.8 | Copyright (c) 2026 ywsav (Aries). All rights reserved.
// Official author: ywsav. No reuploads, edits for release, or reuse in other mods without permission. See LICENSE.
// Included in namespace spool after RevSource. This pilot never controls the car.
// FH6 V8apSJx5scE: fifth to fourth at 379.233 s and 391.167 s. A short
// crest, a dip and a catch, not a second long sweep from the old gear.
// Shape parameters are audition values. No pedal telemetry in the reference.
struct TempestaShift {
    static constexpr int rpmBank[5]={2350,3500,4680,5850,7410};
    const RevSource* tail=nullptr;
    float tailPos=0,tailStep=0,center=0;
    int blend=0;
    float base=0, road=0, seen=0, seenSpeed=0;
    float phase=0, step=0, landed=0, high=0, weight=0, attack=0;
    // Lwfg3PFXrKc shows 5-4-3 at 142.000/142.233 and 162.600/162.933.
    // Only timing transfers from that modified car. Voicing is an audition.
    float ratioFloor=0, crest=0, dip=0, accent=0, carry=0, entry=0, overshoot=0;
    int confirm=0;
    const RevSource* voice=nullptr;
    pairshift::Voice pair,priorPair;
    float pairPitch=0,priorPitch=0;

    template<class State> void render(State& s,const Input& in,float* out,float cabin) {
        const auto& cfg=*s.source->profile;
        const bool allowed=in.running && in.car==cfg.car && in.aggressive &&
                           !in.launch && in.gas<=.18f;
        const bool braking=in.brake>=.04f || in.handbrake;
        const bool eligible=allowed && in.speed>=8 && in.rpm>=1200 &&
                            (braking || in.gas<=.06f);
        if(!eligible){
            s.available=s.off=confirm=0;
            if(!allowed || in.speed<1 || in.rpm<600) s.fading=true;
        }else if(++s.off>=5){
            s.off=0;
            const int back=(s.cursor-std::min(32,s.available)+32)&31;
            const float from=s.rpm[back],v=s.speed[back];
            // Require an increasing RPM / road-speed ratio AND a real RPM
            // rise. Ignore normal slowing, wheelspin, single-frame spikes,
            // launch and the previous shift's own return to engine braking.
            const auto qualifies=[&](float rpm,float speed){
                const float minRise=braking?cfg.minRise:cfg.coastRise;
                const float fraction=braking?cfg.fraction:cfg.coastRatio;
                const float loss=braking&&!in.handbrake?-.01f:.025f;
                return rpm>=1200 && in.rpm>=(braking?cfg.minRPM:cfg.coastFloor) &&
                       in.speed<=speed-loss && in.speed>=speed-4.f &&
                       in.rpm<=in.redline && in.rpm<1.82f*rpm &&
                       in.rpm-rpm>=std::max(minRise,rpm*fraction) &&
                       in.rpm*speed>rpm*in.speed*(1.f+fraction*.93f);
            };
            // A second gear must clear the last catch, not merely rebound
            // from the intervening dip. Compare two points 60 ms apart
            // before the new rise. No extra telemetry or history buffer.
            const bool quick=s.age<390;
            const auto freshGear=[&]{
                return !quick || (in.rpm>ratioFloor*in.speed*1.065f && !s.fading);
            };
            if(confirm){
                if(++confirm>13 || !qualifies(base,road) || !freshGear())confirm=0;
                else if(in.rpm!=seen || in.speed!=seenSpeed){
                    const bool joined=s.age<s.duration && s.lastGain>0 && voice;
                    s.start=base;
                    s.coast=in.handbrake?0.f:1.f-ramp(.04f,.55f,in.brake);
                    s.target=landed=in.rpm;
                    ratioFloor=in.rpm/in.speed;
                    const int stage=std::clamp(in.stage,0,4);
                    const bool turbo=is_turbo(static_cast<Kind>(in.kind));
                    const float tune=std::max(.25f*stage,turbo?.65f:0.f);
                    const float load=ramp(.09f,.32f,(in.rpm-base)/base);
                    accent=tune*(.78f+.22f*load);
                    crest=cfg.peak+(cfg.coastPeak-cfg.peak)*s.coast+4.f-9.f*accent;
                    dip=cfg.settleAt+(cfg.coastSettle-cfg.settleAt)*s.coast+6.f-12.f*accent;
                    overshoot=cfg.overshoot*(.54f+.42f*accent)*(.75f+.25f*load)*(1.f-.20f*s.coast);
                    // Use a single phase-continuous voice. A gap or an open
                    // door keeps the cabin/exterior transition in the mixer.
                    if(!joined){
                        voice=s.source->running[cabin>.5f?1:0];
                        if(!voice || !voice->frames)voice=s.source;
                        phase=float((unsigned(s.events)*7919u+unsigned(base)*5u)%unsigned(voice->frames-480));
                        step=std::clamp((base+.34f*(in.rpm-base))/cfg.center,.30f,cfg.maxStep);
                        s.lastGain=0;
                    }
                    // Keep phase, rate and gain continuous across close pairs.
                    entry=step*cfg.center;
                    carry=s.lastGain;
                    weight=(.73f+.27f*load)*(.84f+.04f*stage)*(1.f-.15f*s.coast);
                    attack=cfg.attack+(cfg.coastAttack-cfg.attack)*s.coast+4.f-8.f*accent;
                    s.duration=cfg.length+int((cfg.coastLength-cfg.length)*s.coast+9.f-23.f*accent);
                    if(s.source->paired){
                        // Trial envelopes: the manual six has a broader throttle
                        // opening. The V12 returns to engine braking sooner.
                        const bool six=cfg.car==rb26Shift.car;
                        if(joined){priorPair=pair;priorPitch=pairPitch;}
                        blend=joined?18:0;
                        pair.start(*s.source->paired,in.rpm,17u+unsigned(s.events)*7u,cabin>.5f && !in.gap);
                        entry=std::max(in.rpm*(six?.84f:.87f),base+.40f*(in.rpm-base));
                        pairPitch=entry;
                        // 70/30 timing targets, not a second recording on top.
                        // 6GaWq38Zf9A ~118 s 6->5, AdgtMx1g_RA 215/217 s
                        // 5->4->3. These are audition settings, not telemetry.
                        // Use the real reference profiles only for timing.
                        // FhSDaQSz4oY ~2 & 4.8 s has a broad chest after the crest.
                        const auto shape=[](float fh,float road){return .70f*fh+.30f*road;};
                        const float k=s.coast;
                        if(cfg.car==demonShift.car || s.source->paired->fleetCar){
                            // Retain the Gauntlet's measured rise and catch using the new HEMI recordings.
                            entry=std::max(in.rpm*.81f,base+.30f*(in.rpm-base));
                            pairPitch=entry;
                            overshoot=cfg.overshoot*ramp(.10f,.24f,(in.rpm-base)/base)*(1.f-.2f*k);
                            weight*=1.02f;
                            if(cfg.car==m6Shift.car){
                                // S85. The running bank already played the first part of the climb.
                                // Keep the gear confirmation and peak time. Let the actual coast
                                // recording carry the release instead of repeating a tall sweep.
                                entry=std::max(in.rpm*.845f,base+.38f*(in.rpm-base));
                                pairPitch=entry;
                                overshoot*=.56f;
                                dip+=21.f+8.f*k;
                                s.duration+=int(91.f+17.f*k);
                            }else if(s.source->paired->coastCarry){
                                // Slower boxes carry more of the recorded coast through the handoff.
                                const float carry=ramp(235.f,335.f,cfg.length*.5f);
                                pairPitch=entry=std::max(.835f*in.rpm,base+.36f*(in.rpm-base));
                                overshoot*=.68f-.10f*k;
                                dip+=14.f+6.f*k+6.f*carry;
                                s.duration+=int(56.f+14.f*k+24.f*carry);
                            }
                        }else{
                        crest=shape((six?155.f:101.f)+k*(six?32.f:20.f),cfg.peak+(cfg.coastPeak-cfg.peak)*k)-11.f*accent;
                        dip=crest+shape((six?150.f:118.f)+22.f*k,
                            cfg.settleAt-cfg.peak+(cfg.coastSettle-cfg.coastPeak-cfg.settleAt+cfg.peak)*k);
                        overshoot=shape((six?.027f:.021f)+.009f*accent,cfg.overshoot*.65f);
                        attack=shape((six?100.f:70.f)+18.f*k,cfg.attack+(cfg.coastAttack-cfg.attack)*k);
                        s.duration=int(shape((six?575.f:465.f)+50.f*k,cfg.length+(cfg.coastLength-cfg.length)*k));
                        weight*=six?1.03f:1.05f;
                        }
                    }else if(s.source->recorded){
                        // Stroke-aligned acceleration to closed-throttle recordings.
                        // The engine already climbed part of the way before confirmation.
                        // Keep a short old tail only if a new real gear interrupts it.
                        tail=joined?voice:nullptr;tailPos=phase;tailStep=step;
                        blend=joined?12:0;
                        int k=0;
                        while(k<4 && in.rpm>.5f*(rpmBank[k]+rpmBank[k+1]))++k;
                        voice=s.source->recorded+k;
                        center=float(rpmBank[k]);
                        entry=std::max(in.rpm*.86f,base+.43f*(in.rpm-base));
                        step=std::clamp(entry/center,.55f,1.32f);
                        phase=0;
                        crest=84.f-13.f*accent+19.f*s.coast;
                        dip=crest+123.f+16.f*s.coast;
                        overshoot=.025f+.012f*accent;
                        attack=crest*.71f;
                        s.duration=438+int(42.f*s.coast);
                        weight*=.90f;
                    }
                    s.age=0;s.fading=false;++s.events;
                    confirm=s.available=0;
                }
            }else if(s.age>=180 && s.available>=20 && freshGear()){
                const int mid=(s.cursor+12)&31; // 100 ms ago
                const float prior=quick?s.rpm[mid]:from, speed=quick?s.speed[mid]:v;
                const bool settled=!quick || (s.available==32 &&
                    std::abs(prior*v-from*speed)<=.035f*from*speed);
                if(settled && qualifies(prior,speed)){
                    base=prior;road=speed;seen=in.rpm;seenSpeed=in.speed;confirm=1;
                }
            }
            s.rpm[s.cursor]=in.rpm;s.speed[s.cursor]=in.speed;
            s.cursor=(s.cursor+1)&31;s.available=std::min(32,s.available+1);
        }
        if(s.age>=s.duration){if(s.age<390)++s.age;return;}
        const float ms=float(++s.age);
        const float lock=dip+56.f;
        if(!s.fading){
            if(ms<=crest)s.target=std::max(s.target,in.rpm);
            // Keep the first gear's reference independent of the long recorded
            // tail. Freeze it before the 180 ms rapid-shift detector can arm.
            if(ms<=std::min(dip,154.f) && in.speed>=8)ratioFloor=std::max(ratioFloor,in.rpm/in.speed);
            // Stay on the landed gear during a second unconfirmed RPM jump.
            // Bound one-frame disturbances before smoothing the moving target.
            const float follow=std::clamp(in.rpm-landed,-.105f*landed,.105f*landed);
            landed+=follow*(ms<dip?.038f:.055f);
        }
        const float delta=s.target-s.start;
        high=std::min(in.redline,s.target+std::min(.32f*delta,s.target*overshoot));
        // Match the new moving target. The old gear already sounded through
        // EngineTone. Only the uncompleted portion of the rise belongs here.
        const float fall=ramp(crest,dip,ms);
        const float pitch=entry+(high-entry)*ramp(0,crest,ms)+(landed-high)*fall*(1.38f-.38f*fall);
        if(s.source->paired){
            const float toCoast=ramp(crest-9.f,dip+26.f,ms);
            float gain=(carry+(weight-carry)*ramp(0,attack,ms))*(1.f-.20f*toCoast)
                     *(1.f-ramp(dip-15.f,float(s.duration),ms));
            if(s.fading)gain=std::min(gain,s.lastGain*.8f);
            for(int i=0;i<kStep;++i){
                const float u=(i+1.f)/kStep;
                float y=pair.read(pairPitch+(pitch-pairPitch)*u,pair.mix+(toCoast-pair.mix)*u);
                if(blend){
                    const float old=priorPair.read(priorPitch,priorPair.mix);
                    y=old+(y-old)*ramp(0.f,18.f,18.f-blend+u);
                }
                out[i]+=y*(s.lastGain+(gain-s.lastGain)*u);
            }
            if(blend)--blend;
            pairPitch=pitch;pair.mix=toCoast;s.lastGain=gain;
            if(s.fading&&gain<.0001f){s.age=s.duration;s.lastGain=0;}
            return;
        }
        const bool recorded=s.source->recorded!=nullptr;
        const float next=recorded?std::clamp(pitch/center,.55f,1.32f):
                                  std::clamp(pitch/cfg.center,.30f,cfg.maxStep);
        // Offload the steady note to EngineTone. A light recovery follows
        // the torque dip with no duplicate pulse, crackle or delayed voice.
        const float attackGain=ramp(0,attack,ms);
        const float release=1.f-(.48f+.12f*accent)*ramp(crest+12,dip,ms)
                            +(.09f+.08f*accent)*ramp(dip,lock,ms);
        float end=(carry+(weight-carry)*attackGain)*release*(1.f-ramp(lock-8,float(s.duration),ms));
        if(recorded){
            const float close=1.f-.36f*ramp(crest+9.f,dip,ms);
            end=(carry+(weight-carry)*attackGain)*close*(1.f-ramp(dip-24.f,float(s.duration),ms));
        }
        if(s.fading)end=std::min(end,s.lastGain*.80f);
        for(int i=0;i<kStep;++i){
            const float u=(i+1.f)/kStep;
            float sample=voice->read(phase);
            if(blend){
                const float older=tail->read(tailPos);
                sample=older+(sample-older)*ramp(0.f,12.f,12.f-blend+u);
                tailPos+=tailStep;
                if(tailPos>=tail->frames)tailPos-=tail->frames-480;
            }
            out[i]+=sample*(s.lastGain+(end-s.lastGain)*u);
            phase+=step+(next-step)*u;
            if(phase>=voice->frames)phase-=voice->frames-480;
        }
        if(blend)--blend;
        step=next;s.lastGain=end;
        if(s.fading&&end<.0001f){s.age=s.duration;s.lastGain=0;}
    }
};
