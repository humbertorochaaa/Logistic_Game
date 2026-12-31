using static System.Math;
partial class Art {
    static void Window(int i,bool back){
        int c=back?0x73afbf:0x85c8d3;
        if(back){
            F(i,1,48,29,22,dark);
            for(int u=i+1;u<i+28;u+=7)for(int j=49;j<69;j+=10){
                F(u,1,j,6,8,c);F(u,1,j+5,6,3,hi(c,.22));
                wire(u,1,j,u+4,1,j+8,hi(c,.44),2);F(u,1,j,6,1,0x49859d);
            }
            B(i,1,29,1,47,2,0xe1ece0,steel,iron);
        }else{
            S(1,i,48,29,22,dark);
            for(int u=i+1;u<i+28;u+=7)for(int j=49;j<69;j+=10){
                S(1,u,j,6,8,c);S(1,u,j+5,6,3,hi(c,.32));
                wire(1,u,j,1,u+4,j+8,hi(c,.5),2);S(1,u,j,6,1,0x4e91a5);
            }
            B(1,i,1,29,47,2,0xf4f3d4,lite,steel);
        }
    }
    static void Warehouse(int filial=0){
        Begin(1600,960,778,328); // Sobreposição estática
        sh(-1,0,187,140,-12,0x708090);
        B(-2,-2,188,141,-12,12,0xb7bdbc,0x637884,0x475c70,ink);
        for(int i=0;i<186;i+=12)F(i,139,-11,1,10,iron);
        for(int j=0;j<139;j+=12)S(186,j,-11,1,10,dark);
        for(int i=0;i<185;i+=12)for(int j=0;j<138;j+=12){
            int w=Min(12,185-i),d=Min(12,138-j);
            T(i,j,w,d,0,pick(0xb7bcbc,0xbcc0bb,0xbac0be,0xbfc3c0,0xbabfbb));
            wire(i,j,0,i+w,j,0,0xa4abae);wire(i,j,0,i,j+d,0,0xa9b1b3);
            wire(i,j+1,0,i+w,j+1,0,0xc4c8c3);
            for(int k=0;k<6;k++){P p=I(i+R(w),j+R(d));rect(p.x,p.y,1+R(3),1,pick(0xa9b5b5,0xc5c8bf));}
        }
        T(0,0,183,9,0,0x94a3a8);T(0,0,11,138,0,0x8b9aa4);
        for(int j=0;j<138;j+=16) T(0,j,19,3,0,0x94a3a8);
        if(filial==0){
        // Trilhas de segurança para a empilhadeira
        foreach(int k in new[]{41,100}){
            T(k,22,1,78,0,0xfdd04c);
            for(int j=26;j<100;j+=9)T(k+2,j,1,4,0,white);
        }
        T(41,101,60,1,0,0xffce4a);
        for(int i=1;i<182;i+=8){T(i,133,4,1,0,white);}
        for(int i=0;i<4;i++){
            int x=3+i*10;T(x,83,6,14,0,0xe7e0ce);
        }
        for(int i=0;i<9;i++)T(138+i*5,47,2,12,0,0xece8d5);
        for(int i=0;i<15;i++)T(176,49+i*5,6,2,0,white);
        for(int i=0;i<4;i++){
            int x=115+i*19;T(x,63,12,1,0,sun);T(x,128,12,1,0,sun);
        }
        for(int j=26;j<=72;j+=23){
            wire(48,j+4,0,51,j,0,white,2);wire(51,j,0,54,j+4,0,white,2);
        }
        T(58,79,23,20,0,0xffd24b);T(59,80,21,18,0,0x849399);
        for(int j=0;j<8;j++)wire(59+j*2,80,0,65+j*2,98,0,0x909da0,2);
         }
        // Paredes, telhas, janelas e travessas
        B(-3,-3,189,4,0,83,0x96aab1,0x8ea4af,0x4b6075,ink);
        B(-3,-3,4,142,0,83,0xb5c6bf,0x567182,0xbbc9c6,ink);
        for(int i=0;i<186;i+=3){
            F(i,1,26,1,51,0x829ba9);F(i+.5,1,28,.5,49,0xa3b8bc);
        }
        for(int j=1;j<139;j+=3){
            S(1,j,25,1,54,0x9db5b7);S(1,j+1,25,.5,54,0xd1dacf);
        }
        F(1,1,0,185,24,0x306174);S(1,1,0,138,24,0x35798a);
        for(int z=0;z<3;z++){
            int col=new[]{0x213c52,0xffb032,0xf37932}[z];
            F(1,1,z==0?0:20+z*2,185,3,col);S(1,1,z==0?0:20+z*2,138,3,col);
        }
        for(int i=0;i<5;i++)Window(6+i*37,true);
        Window(4,false);Window(107,false);
        B(-3,-3,189,5,77,6,0x5a8791,0x22405a,0x162f48,ink);
        B(-3,-3,5,142,77,6,0x73a5a9,0x254560,0x315c72,ink);
        for(int i=0;i<=185;i+=37){
            B(i-1,-2,3,6,0,81,steel,0x34536a,dark,ink);
            F(i,4,1,1,78,steel);B(i-1,3,3,2,72,3,steel,dark,ink);
            B(i-1,3,3,2,71,1,white,white,0xa5d7d0);
        }
        for(int i=1;i<=138;i+=34){
            B(-2,i-2,6,3,0,81,steel,0x35566e,0x4a7080,ink);S(4,i-1,1,1,78,0x8da9ac);
            B(0,i-1,5,3,0,12,sun,0xb56225,0xffac29,ink);
            S(5,i-1,6,3,3,ink);B(3,i-2,3,3,71,3,steel,dark,ink);
            S(6,i-2,71,3,1,white);
        }
        // Letreiro de chapa esmaltada com moldura
        B(3,38,2,61,35,33,0x5f8791,ink,0x102a43,ink);
        S(5,39,37,59,29,0x16475b);
        S(5,41,39,55,1,0x65c6bf);
        S(5,41,63,55,1,sun);
        if(filial>0){
            Label(new[]{"","VILA","CENTRO","NAUTICA"}[filial],I(5,filial==1?85:93,60),filial==3?3:4,white,-1);
            Save("vazio"+filial);return;
        }
        Label("SANTOS",I(5,92,61),4,white,-1);
        // Escritório de despacho, armários e bebedouro
        sh(6,10,9,15);
        for(int j=11;j<27;j+=5){
            B(5,j,7,5,0,22,0x90abac,iron,0x4a7690,ink);
            for(int k=0;k<3;k++)S(12,j+1,16+k*2,3,1,dark);
            S(12,j+1,9,1,2,white);
        }
        sh(6,35,11,38);
        B(7,34,10,37,0,10,0xe8cd9a,0x74604e,0x937961,ink);
        for(int j=35;j<=62;j+=9){S(17,j,1,8,8,0x4f6771);S(17,j+2,6,4,1,lite);}
        foreach(int j in new[]{37,54}){
            B(11,j,2,11,10,3,iron,ink,dark);B(10,j,2,12,13,11,steel,ink,ink,ink);
            S(12,j+1,14,10,8,0x15959e);
            for(int k=0;k<4;k++)S(12,j+2,15+2*k,3+R(5),1,0x88fdd2);
            B(14,j+1,3,7,10,1,0x304763);T(15,j+2,1,4,11,steel);
        }
        B(7,72,6,6,0,12,white);B(8,73,4,4,12,7,0x6dd5eb,0x55aaca,0x32799b,iron);
        for(int i=0;i<2;i++)for(int j=0;j<2;j++){
            int x=5+i*18,y=102+j*17;
            sh(x,y,16,13);Pallet(x,y,0,16,13);
            for(int k=0;k<(i+j==0?2:1);k++)for(int n=0;n<4;n++)Box(x+n%2*8,y+n/2*6,4+9*k,7,6,9,pick(3,0,2,1,4));
        }
        // Proteção frontal de aço
        for(int i=82;i<184;i+=17){
            B(i,136,2,2,0,8,sun,0xe98520,0xbe5924,ink);
            wire(i,137,4,i+17,137,4,iron,2);wire(i,137,8,i+17,137,8,sun,2);
        }
        B(184,136,2,2,0,9,sun,red,iron,ink);
        // Boca da doca e batentes
        B(34,137,39,5,-12,12,0x536978,dark,ink,ink);
        for(int i=34;i<73;i+=4)T(i,138,2,4,0,sun);
        T(42,136,23,6,0,steel);
        for(int j=137;j<142;j++)wire(42,j,0,65,j,0,j%2==0?lite:iron);
        foreach(int i in new[]{35,69}){
            B(i,135,3,4,0,14,sun,0xf88d23,0xb76221,ink);
            for(int j=2;j<13;j+=6)F(i,139,j,3,3,ink);
            B(i,138,3,1,14,2,0x7cffb3,0x33dc81,teal,ink);
        }
        B(78,139,24,1,-11,10,dark,0x1d4055,ink,ink);Label("DOCA 01",I(82,140,-3),1,white);
        // Embalagens e carrinho de saída
        sh(110,32,19,14);Load(119,39,0,5,0);
        sh(133,32,19,14);Load(142,39,0,6,3);
        for(int i=0;i<3;i++){sh(160,27+i*6,11,5);B(160,27+i*6,11,5,0,6,0x74b9bf,teal,0x23677a,ink);}
        Save("piso_ativo");
    }
    static void Rack(int x,int id){
        int y=4;
        sh(x,y,31,19,0,0x758695);
        B(x,y,30,1,0,62,iron,0x455064,dark,ink);
        foreach(int i in new[]{x,x+30})B(i,y,1,2,0,64,0x5385a8,0x335777,ink,ink);
        for(int k=0;k<3;k++){
            int z=2+k*21;
            B(x,y,30,18,z-2,2,0x726456,red,0xca4d22,ink);
            if(id!=1){
                int count=R(3)==0?2:3;
                for(int i=0;i<count;i++){
                    int w=30/count,h=R(6)+9;
                    int type=pick(0,1,2,0,3,1,2,4,5,6);
                    Box(x+1+i*w,12,z,w-1,9,h,type);
                    if(R(3)==0&&h<13)Box(x+1+i*w,13,z+h,w-1,8,6,type);
                }
            }
        }
        Frente(x,id);
    }
    static void Frente(int x,int id){
        int y=4;
        for(int k=0;k<3;k++){
            int z=k*21;
            F(x,y+18,z,31,3,0xf17929);F(x,y+18,z+2,31,1,0xffb637);
            F(x+13,y+18,z,5,2,white);F(x+14,y+18,z,2,1,ink);
        }
        for(int j=0;j<2;j++){
            int i=x+j*30;
            B(i,y+17,1.5,2,0,65,0x769eb1,0x325c87,0x233d5d,ink);
            F(i,y+19,0,.5,63,0x75a7bd);
            for(int k=0;k<15;k++)F(i+.5,y+19,3+k*4,.5,1,ink);
            B(i-.5,y+16,2,4,0,6,sun,0xe78921,0x884c25,ink);
        }
        B(x,20,31,2,62,3,0xffad45,0xe96a22,0xaa4521,ink);
        B(x+11,21,10,1,58,8,iron,dark,ink,ink);
        Label("A"+(id+1),I(x+12.5,22,65),1,sun);
        if(id==4)for(int k=0;k<3;k++){
            wire(x+31,6,2+21*k,x+31,21,20+21*k,iron,2);
            wire(x+31,21,2+21*k,x+31,6,20+21*k,iron,2);
        }
    }
    static void Equipment(){
        Begin(1600,960,778,328);
        for(int i=0;i<5;i++)Rack(23+i*32,i);
        Save("racks_ativos");registrar=false;
        Begin(1600,960,778,328);
        for(int i=0;i<5;i++)if(i!=1)Frente(23+i*32,i);
        Save("longarinas");
        for(int k=0;k<=6;k++){Begin(76,51,38,28);Load(0,0,0,k);Save("palete"+k);}
        for(int k=0;k<7;k++){Begin(42,35,21,22);Box(-4,-3,0,8,6,7+k%3,k);Save("caixa"+k);}
        Begin(480,260,220,-113);
        // Esteiras de roletes com pés reguláveis
        foreach(int x in new[]{98,112,126,140,152})foreach(int y in new[]{74,117}){
            for(int j=-6;j<=6;j+=12){
                sh(x,y+j,2,2);B(x,y+j,2,2,0,9,steel,iron,dark,ink);B(x,y+j,2,2,0,2,sun,red,iron);
            }
        }
        for(int x=73;x<98;x+=13){sh(x,111,2,14);B(x,111,2,14,0,8,iron,iron,dark,ink);}
        for(int y=86;y<110;y+=12){sh(146,y,13,2);B(146,y,13,2,0,8,steel,iron,dark,ink);}
        B(91,67,68,14,7,4,steel,iron,dark,ink);
        B(145,81,14,29,7,4,steel,iron,dark,ink);
        B(66,110,93,14,7,4,steel,iron,dark,ink);
        foreach(int y in new[]{74,117}){
            int x=y==74?91:66;
            T(x+1,y-6,157-x,12,11,0x243c50);
            F(x+1,y+7,9,144-x,1,0x4dc1ba);
            for(int i=x+3;i<157;i+=9){
                F(i,y+7,8,1,2,white);
                B(i,y+6,1,1,10,2,0x61ccc4,teal,dark);
            }
            B(x,y-7,2,14,9,3,0xffcc48,0xf3931d,red,ink);
            for(int j=-5;j<7;j+=3)T(x,y+j,2,1,12,ink);
        }
        T(146,80,12,31,11,0x243c50);
        for(int j=70;j<122;j+=7){S(159,j,8,1,2,white);B(158,j,1,1,10,2,0x61ccc4,teal,dark);}
        B(122,65,6,3,0,29,0x91a9bb,teal,iron,ink);
        Save("esteiras");
        Begin(80,80,39,49);
        B(-3,6,6,3,0,29,0x94cfcb,0x367584,0x265865,ink);
        B(-3,-9,6,18,27,5,0xb2dcdb,teal,0x398193,ink);
        F(-2,9,21,4,5,ink);F(-1,9,23,2,2,0x79ffb4);
        for(int j=-6;j<=6;j+=3)S(3,j,28,1,2,dark);
        Save("leitor");
    }
}

