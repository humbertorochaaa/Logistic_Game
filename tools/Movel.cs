using System;
using System.IO;
using static System.Math;
partial class Art {
    static void Wheel(int x,int y,int z,int r){
        var p=I(x,y,z);
        int a=p.x,b=p.y;
        ellipse(a-3,b-1,r,r+2,ink);
        ellipse(a,b,r,r+2,0x142135);ellipse(a,b,r-2,r,0x293649);
        ellipse(a,b,r-3,r-1,0x111d2b);ellipse(a,b-1,r-4,r-3,0xc0c9bf);
        ellipse(a+1,b,r-5,r-4,0x627182);ellipse(a,b,2,3,ink);
        rect(a-2,b-4,2,1,white);rect(a+2,b+2,1,2,white);
    }
    static void Truck(){
        Begin(curva==null?318:444,262,222,76);
        // Origem no piso da doca, no centro da traseira
        sh(-12,0,27,77,-12,0x667380);
        sh(-11,2,23,75,-12,0x4c596a);
        B(-10,2,20,72,-4,4,0x45556b,0x212d3d,0x1b2f40,ink);
        Save("chassi");Begin(curva==null?318:444,262,222,76);
        foreach(int j in new[]{10,19,46,69}){Wheel(-8,j,-3,7);Wheel(11,j,-3,8);}
        B(10,26,2,14,-8,8,0x94adb5,iron,0x758e98,ink);
        for(int j=28;j<=38;j+=8)S(12,j,-8,1,8,iron);
        Save("rodas");Begin(curva==null?318:444,262,222,76);
        B(-12,0,24,56,0,40,0xfff4d9,0xd7dfd3,0xdee7dd,ink);
        for(int j=3;j<54;j+=4)S(12,j,2,.5,36,0xc9d9d3);
        for(int j=1;j<56;j++) {
            int h=(int)(9+4*Sin(j/9.0));
            S(12,j,2,1,h,0x136974);
            S(12,j,h+2,1,2,0x48b6af);S(12,j,h+4,1,1,0xf4a637);
        }
        S(12,0,0,56,3,iron);S(12,0,38,56,2,0x92a5ac);
        for(int j=2;j<56;j+=5){S(12,j,1,2,1,j%2==0?white:red);T(-11,j,22,1,40,0xf6e8cc);}
        for(int i=-11;i<=11;i+=22)T(i,1,1,54,40,0xb4c5c0);
        for(int i=0;i<4;i++)T(-9+i*5,2,2,15,40,0xf5e5c8);
        // Marca da transportadora
        S(12,5,18,46,16,0xdee7dd);
        if(curva==null)Label("COSTA",I(12,38,34),3,0x14506a,-1);else LogoCurva();
        
        for(int k=0;k<2;k++){
            int j=48-k*5;
            wire(12,j,31,12,j-4,25,0xf1772b,5);wire(12,j-4,25,12,j,19,0xf1772b,5);
        }
        for(int j=0;j<56;j+=55){S(12,j,2,1,36,steel);S(12,j,32,1,4,sun);}
        Save("bau_fechado");Begin(curva==null?318:444,262,222,76);
        B(-10,56,20,3,0,26,iron,dark,ink,ink);
        B(-11,58,22,18,1,23,0xf89c39,red,0xc84226,ink);
        B(-11,59,22,15,23,8,0xff8b2a,0xe95320,0xbf391f,ink);
        // Defletor de teto
        B(-10,58,20,6,30,5,0xff973b,0xff7026,0xd3461e,ink);
        poly(0xff8730,I(-10,64,35),I(10,64,35),I(10,70,31),I(-10,70,31));
        poly(0xb63820,I(10,64,35),I(10,70,31),I(10,64,31));
        B(-11,72,22,6,1,20,0xff7725,0xf26524,0xbe3724,ink);
        F(-10,78,12,20,12,ink);F(-9,78,13,18,10,0x28526b);F(-9,78,18,18,5,0x427a8b);
        wire(-7,78,14,-2,78,22,0x76a4ae,2);wire(-5,78,14,0,78,22,0x5d919a);
        S(11,63,12,13,12,ink);S(11,64,13,10,10,0x235068);S(11,64,19,10,4,0x36748b);
        S(11,68,13,1,10,ink);S(11,62,4,1,20,0x94341e);S(11,64,9,3,2,ink);
        B(-11,74,22,4,24,1,0xffae42,0xff9b33,red,ink);
        F(-8,78,1,16,9,ink);
        for(int j=2;j<10;j+=2)F(-7,78,j,14,1,iron);
        F(-2,78,5,4,2,lite);
        B(-11,77,22,2,-6,6,iron,dark,ink,ink);
        for(int i=0;i<2;i++){int x=i*17-11;F(x,78,1,5,4,0xfeb13d);F(x+1,78,2,3,3,white);F(x+1,79,-4,3,1,white);}
        F(-3,79,-5,6,3,white);F(-2,79,-4,4,1,iron);
        foreach(int i in new[]{-13,13}){
            wire(i,76,22,Sign(i)*10,76,22,ink,2);B(i-1,74,2,2,14,8,iron,dark,ink,ink);
        }
        Wheel(11,69,-3,8);S(12,59,-5,5,3,steel);S(12,59,-1,5,2,iron);
        Save("cabine");
    }
    static double cs,sn;
    static P Rot(double x,double y,double z)=>I(cs*x+sn*y,-sn*x+cs*y,z);
    static void RB(double x,double y,double w,double d,double z,double h,int c){
        P[] a={Rot(x,y,z),Rot(x+w,y,z),Rot(x+w,y+d,z),Rot(x,y+d,z)};
        P[] b={Rot(x,y,z+h),Rot(x+w,y,z+h),Rot(x+w,y+d,z+h),Rot(x,y+d,z+h)};
        for(int i=0;i<4;i++){
            int j=(i+1)%4;
            if(a[i].x<a[j].x)continue;
            int k=shade(c,a[j].y<a[i].y?.13:.37);
            poly(k,a[i],a[j],b[j],b[i]);L(a[i],a[j],ink);L(a[i],b[i],shade(k,.6));L(a[j],b[j],shade(k,.6));
        }
        poly(hi(c,.14),b);
        for(int i=0;i<4;i++)L(b[i],b[(i+1)%4],shade(c,.6));
    }
    static void Lift(int frame,bool mast){
        double ang=frame*PI/8;
        cs=Cos(ang);sn=Sin(ang);
        if(mast){
            for(int i=-5;i<=5;i+=10)RB(i-1,9,2,2,2,36,iron);
            RB(-6,9,12,2,36,2,dark);RB(-1,9,2,1,5,27,steel);
            return;
        }
        RB(-7,-10,14,20,3,6,0x37485c);
        RB(-7,-11,14,17,7,6,0xffae14);
        RB(-7,-11,14,5,12,5,0xffb626);
        RB(-5,-11,10,1,9,3,dark);RB(-2,-11,4,1,10,1,white);
        foreach(int i in new[]{-7,7})foreach(int j in new[]{-7,6}){
            P p=Rot(i,j,5);if((cs-sn)*i<0)continue;
            ellipse(p.x,p.y,5,6,ink);ellipse(p.x,p.y,4,5,0x293648);
            ellipse(p.x,p.y,3,3,0xe89925);ellipse(p.x,p.y,2,2,iron);dot(p.x,p.y,lite);
        }
        RB(-3,-4,6,4,13,6,iron);RB(-3,-3,6,5,14,6,0x149e98);
        var a=Rot(0,-1,23);
        ellipse(a.x,a.y,5,5,ink);ellipse(a.x,a.y,4,4,0xd88751);
        ellipse(a.x,a.y-3,5,3,sun);rect(a.x-6,a.y-2,13,2,0xf68922);
        for(int i=-1;i<2;i+=2){
            L(Rot(i*3,0,18),Rot(i*2,4,16),0xf0a85d,3);
            foreach(int j in new[]{-6,6})RB(i*5-1,j,1.5,1.5,12,17,dark);
        }
        RB(-6,-7,12,15,28,2,0xffb322);
        for(int i=-4;i<=4;i+=4)L(Rot(i,-5,30),Rot(i,5,30),0x926332,2);
        RB(-5,-6,2,2,30,3,0xff6d1e);
    }
    static void Vehicles(){
        Truck();
        for(int f=0;f<16;f++){
            Begin(116,104,58,77);
            if(Cos(f*PI/8)+Sin(f*PI/8)<=0){Lift(f,true);Lift(f,false);}
            else{Lift(f,false);Lift(f,true);}
            Save("lift"+f);
        }
    }
}

