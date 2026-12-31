using System;
using static System.Math;
partial class Art {
    // Projeção da geometria local do veículo em 81 direções, incluindo o texto no lado oposto.
    static double gc,gs;
    static int[] curva;
    static int quadro;
    static void LogoCurva(){
        if(gc-gs<0.07)return;
        string t="COSTA";
        for(int i=0;i<t.Length;i++){
            var rows=glyph[t[i]].Split('/');
            for(int j=0;j<5;j++)for(int k=0;k<3;k++)if(((rows[j][0]-48)&(4>>k))!=0){
                double u=(i*4+k)*1.5;
                S(12,quadro>40?9+u:36.5-u,31-j*3,1.5,3,0x14506a);
            }
        }
    }
    static void Captura(string id){
        if(id=="moto")return;
        int x0=quadro%9*W,y0=quadro/9*H;
        for(int j=0;j<H;j++)for(int i=0;i<W;i++){
            int cor=im[j*W+i];
            if(cor==0)continue;
            int x=quadro>40?W-i:i;
            if(x<W)curva[(j+y0)*9*W+x0+x]=cor;
        }
    }
    static void Curvas(){
        foreach(bool bike in new[]{false,true}){
            int w=bike?144:444,h=bike?92:262;
            curva=new int[w*h*81];
            for(quadro=0;quadro<=80;quadro++){
                double a=Min(quadro,80-quadro)*PI/160;
                gc=Cos(a);gs=Sin(a);
                if(bike)Moto();else Truck();
            }
            W=w*9;H=h*9;im=curva;curva=null;Save(bike?"curva_moto":"curva");
        }
    }
}
