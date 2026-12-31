using System;
using static System.Math;
partial class Art{
    static void Bush(int x,int y,int w,int h){
        ellipse(x,y,w,h,0x204747);
        for(int i=0;i<40;i++){
            int a=R(w*2-3)-w+2,b=R(h*2-2)-h;
            if(a*a*h*h+b*b*w*w>w*w*h*h)continue;
            int c=b>0?pick(0x29604c,0x296f52):pick(0x599745,0x80af48,0x428549);
            ellipse(x+a,y+b,3+R(3),2+R(2),c);
            rect(x+a-1,y+b-2,3,1,hi(c,.25));
        }
    }
    static void Palm(int a,int b,int size){
        P p=I(a,b,-11);int x=p.x,y=p.y;
        ellipse(x+8,y+1,22,6,0x467555);
        int drift=R(13)-6;
        for(int j=0;j<size;j++){
            int k=x+(int)(drift*Pow(j/(double)size,2));
            rect(k-3,y-j,7,1,0x493f37);rect(k-2,y-j,5,1,(j%5==0?0x72553e:0xaa7445));rect(k-2,y-j,2,1,j%5==0?0xa57b50:0xe8b66d);
        }
        x+=drift;y-=size;
        for(int i=0;i<14;i++){
            double theta=i*2.4;int len=20+R(21);
            double dx=Cos(theta)*len,dy=Sin(theta)*len*.65,arc=12+R(9);
            int col=i<5?0x196051:i<10?0x288456:pick(0x7eba4a,0x57ab4b);
            for(int s=0;s<=len;s++){
                double t=s/(double)len;
                int k=(int)(x+t*dx),l=(int)(y+t*dy-arc*4*t*(1-t));
                int h=(int)(Sin(t*PI)*(5+R(6)));
                line(k,l,k+(int)(dx/len*h*.6),l+h,shade(col,.41),2);
                line(k,l,k+(int)(dx/len*h*.6),l+h-2,col);
                rect(k-1,l-1,2,2,hi(col,.16));
            }
        }
        ellipse(x,y+3,4,3,0x5b4a2b);ellipse(x-2,y+1,2,2,0xb4803f);
    }
    static void Container(int x,int y,int z,int c){
        B(x,y,53,22,z,26,hi(c,.22),c,shade(c,.35),ink);
        for(int j=2;j<52;j+=3){
            F(x+j,y+22,z+2,1,22,shade(c,.23));
            F(x+j+1,y+22,z+2,.5,22,hi(c,.13));
            T(x+j,y+1,1,19,z+26,c);
        }
        for(int j=2;j<=20;j+=5){
            S(x+53,y+j,z+1,.5,24,dark);S(x+53,y+j+.5,z+2,.5,22,lite);
            S(x+53,y+j,z+7,2,1,ink);
        }
        F(x+2,y+22,z+15,13,8,c);Label("SV",I(x+3,y+22,z+23),2,white);
        F(x+48,y+22,z+3,3,4,white);F(x+48,y+22,z+5,2,1,red);
    }
    static void Cone(int x,int y,int z){
        B(x-2,y-2,4,4,z,1,0xef5928,red,0xa33d25,ink);
        P p=I(x,y,z);
        for(int i=1;i<11;i++){
            int w=(11-i)/4+1;rect(p.x-w,p.y-i,2*w,1,i==5||i==6?white:0xf45022);
            dot(p.x+w-1,p.y-i,i==5||i==6?lite:0xaa3921);
        }
    }
    static void StreetLight(int a,int b){
        P p=I(a,b,-12); int x=p.x,y=p.y;
        ellipse(x+4,y,10,3,0x677786);
        rect(x-3,y-9,7,10,ink);rect(x-1,y-65,3,60,ink);
        rect(x-1,y-65,1,60,0x99babe);rect(x-2,y-8,2,7,steel);
        line(x,y-63,x-11,y-62,ink,3);line(x-10,y-62,x-20,y-57,dark,3);
        ellipse(x-20,y-56,7,3,ink);ellipse(x-20,y-57,6,2,steel);rect(x-24,y-55,9,2,white);
    }
    static void Port(int bairro=0){
        Begin(1600,960,778,328);
        if(bairro>0)Cidade(bairro);else{
        for(int i=0;i<H;i++) rect(0,i,W,1,mix(0x154c66,0x36b9b6,Min(1,i/640.0)));
        for(int i=0;i<18000;i++){
            int x=R(W),y=R(H);
            int c=im[x+y*W]&0xffffff;
            rect(x,y,R(24)+3,1+R(3),R(3)==0?hi(c,.07):shade(c,.08));
            if(R(10)==0){rect(x,y,4+R(7),1,hi(c,.38));rect(x+6,y+2,2,1,hi(c,.23));}
        }
        T(-50,-95,680,630,0,0x196378);T(-42,-88,680,630,0,0x18475b);
        B(-34,-81,620,560,-32,20,0x99a7a5);
        for(int j=-80;j<220;j+=12){
            B(-37,j,3,11,-29,17,0xd4cbb2,iron,dark,0x415767);
            if(j%24==-8||j%24==16){B(-39,j,3,4,-31,15,iron,ink,ink);B(-37,j+3,3,3,-12,4,sun,0xbc5824,iron);}
            P p=I(-39,j,-30);rect(p.x-3,p.y,7,1,0x518f98);rect(p.x-8,p.y+2,7,1,0x306d7b);
        }
        for(int i=-32;i<410;i+=18)for(int j=-80;j<390;j+=18){
            T(i,j,18,18,-12,pick(0x99a7ab,0x98a5a9,0x94a0a7,0x95a2a5));
            wire(i,j,-12,i+18,j,-12,0x8e9aa3);wire(i,j,-12,i,j+18,-12,0x8e9aa3);
        }
         }
        // Avenida portuária e canaleta
        T(-170,222,650,78,-12,0x354656);
        T(-170,225,650,72,-12,0x48586a);
        for(int i=0;i<8400;i++){
            P p=I(R(410)-134,225+R(72),-12);
            rect(p.x,p.y,2+R(3),1,pick(0x4c5c70,0x3e4f61,0x556272));
        }
        for(int i=-154;i<400;i+=10){
            if(i<26||i>=126)B(i,218,10,4,-13,2,i%20==0?0xddd6bb:0xc9c4b0,0x68717b,0x414b58,0x596572);
            B(i,298,10,4,-13,2,0xbab9a9,0x68717b,0x414b58,0x596572);
            if(i%40==6)B(i,223,6,2,-12,1,iron);
        }
        for(int i=0;i<2;i++){
            T(-146,228+i*65,570,1,-12,0xbcc6bd);
            T(-146,243+i*3,570,1,-12,0xf2b643);
        }
        for(int j=231;j<292;j+=6)T(6,j,14,3,-12,0xf2e9cf);
        for(int i=-76;i<276;i+=72)foreach(int dir in new[]{-1,1}){
            int a=i+(dir>0?7:0),b=dir>0?261:234;
            T(a,b,10,2,-12,0xd9daca);
            a+=dir>0?10:0;
            poly(0xd9daca,I(a,b-3,-12),I(a+5*dir,b+1,-12),I(a,b+5,-12));
        }
        for(int i=20;i<177;i+=16)T(i,144,8,1,-12,0xeee4c3);
        for(int i=0;i<5;i++){
            T(30+i*41,151,1,61,-12,0xf4cc65);
            T(31+i*41,151,14,1,-12,0xf4cc65);
            T(59+i*41,151,12,1,-12,0xf4cc65);
            B(37+i*41,154,9,2,-12,2,sun,iron,ink);
            B(55+i*41,154,9,2,-12,2,sun,iron,ink);
        }
        for(int j=142;j<220;j+=6)T(12,j,13,3,-12,0xefe9d1);
        for(int j=149;j<219;j+=8)T(80,j,1,4,-12,white);
        for(int i=1;i<=4;i++){if(i<=2)Cone(75,147+i*13,-12);Cone(31,147+i*13,-12);}
        // Jardins
        foreach(var v in new[]{new[]{-28,-68,23,275},new[]{-5,-24,257,17},new[]{203,-4,19,213},new[]{-45,308,280,62},new[]{99,181,80,27}}){
            int x=v[0],y=v[1],w=v[2],d=v[3];
            B(x,y,w,d,-12,3,0xd5d4bf,0x758688,0x586874,iron);T(x+1,y+1,w-2,d-2,-9,0x77a053);
            for(int i=0;i<w*d/3;i++){
                var p=I(x+2+R(w-4),y+2+R(d-4),-9);
                rect(p.x,p.y,2+R(5),1+R(2),pick(0xa2bf5b,0x6a9b4d,0x679547,0x92b757));
            }
        }
        for(int j=-65;j<200;j+=7){
            P p=I(-19,j,-10);Bush(p.x,p.y-3,13+R(6),5+R(6));
        }
        for(int j=0;j<235;j+=8){
            P p=I(j,-17,-10);Bush(p.x,p.y-3,12+R(10),7+R(5));
        }
        if(bairro==0)for(int k=0;k<6;k++){
            int x=10+k*56;Container(x,-72,-12,new[]{teal,0xc25739,0x2d7896,0xd98932,teal,red}[k]);
            if(k%3==2)Container(x,-72,15,0xbb4a32);
            if(k%3!=1)Container(x+3,-48,-12,k%3==2?0x35928b:0x386987);
        }
        for(int j=0;j<202;j+=7){var p=I(211,j,-10);Bush(p.x,p.y-2,16,8);}
        
        for(int j=0;j<210;j+=52)Palm(-16,j,48+R(24));
        Palm(132,-15,68);
        for(int i=0;i<5;i++){P p=I(106+i*15,195,-10);Bush(p.x,p.y,21,11);}
        Palm(113,192,61);Palm(164,192,69);
        for(int i=-28;i<210;i+=14){var p=I(i,314,-10);Bush(p.x,p.y-3,18,10);}
        for(int i=-26;i<210;i+=53)Palm(i,325,65);
        StreetLight(2,216);StreetLight(186,216);
        for(int j=3;j<130;j+=13){
            B(192,j,1,1,-12,11,sun,0xf9982c,0xa6542a,ink);
            if(j<119)for(int z=-8;z<=-2;z+=6)wire(193,j,z,193,j+13,z,sun,2);
        }
        if(bairro!=0){Save("bairro"+bairro);return;}
        for(int j=0;j<7;j++){
            int x=239+(j%2)*60,y=5+(j/2)*50;
            sh(x,y,54,22,-12,0x687a82);
            Container(x,y,-12,j%3==0?0x328b8d:0xbd633b);
            if(j==2)Container(x,y,14,0x276478);
        }
        Save("porto");
        Begin(1600,960,778,328);
        for(int j=0;j<177;j+=47)Palm(214,j,42+R(8));
        Save("frente");
        Begin(124,84,58,38);
        ellipse(61,50,54,19,0x1e5967);
        for(int i=0;i<30;i++){int a=R(28);rect(61-a*2,31+a,2+R(8),1,0x7dc7c2);rect(57+a*2,32+a,2+R(8),1,0xaadad6);}
        B(-16,-8,32,16,-6,8,0xf9b564,0xbe4323,0x843728,ink);
        B(-16,-8,32,16,1,3,0xc7cebd,iron,dark,ink);
        B(-6,-6,14,12,4,11,white,0xfff3cf,0xc6d3c6,ink);
        F(-5,6,9,12,4,0x3b8294);S(8,-5,9,10,4,0x285063);
        wire(1,6,9,1,6,13,white,2);
        B(-7,-7,16,14,15,2,0xff7139,red,0xc94e26,ink);
        B(-12,-2,4,4,4,17,iron,0x294359,ink,ink);
        wire(0,0,17,0,0,30,ink,2);F(0,0,24,6,5,red);wire(-3,0,26,3,0,26,white);
        for(int i=-13;i<18;i+=9){var p=I(i,8,-1);ellipse(p.x,p.y,4,4,ink);ellipse(p.x,p.y,2,2,steel);}
        Save("rebocador");
    }
}


