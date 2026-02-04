clear;                          
dosya=fopen('model.xyz','r');   
veri=fscanf(dosya,'%f',[3 inf]);
fclose(dosya);                  
fi  =veri(1,:);                 
lam =veri(2,:);  
gra =veri(3,:); 
artis=lam(2)-lam(1);            % grid araligini belirler
minfi=min(fi);                  
minlam=min(lam);
nm=length(gra);                 % modeldeki grid sayýsý
ro=pi()/180;
for i=1:nm
    f=round((fi(i)-minfi)/artis+1);     % yeni koordinat sistemi icin hazirlik
    l=round((lam(i)-minlam)/artis+1);     
    fio(f)=fi(i);                       % verileri yerleþtir
    lamo(l)=lam(i);
    grao(f,l)=gra(i);
end
dosya=fopen('egitim.txt','r');
veri=fscanf(dosya,'%f',[3 inf]);
fclose(dosya);
fip =veri(1,:);
lamp=veri(2,:);  
geo =veri(3,:); 
ns  =length(geo);                       % gnss nokta sayisi
for i=1:ns
    f=floor((fip(i)-minfi)/artis+1);    % gnss noktasinin yerini belirler
    l=floor((lamp(i)-minlam)/artis+1);  
    altenl=fio(f);                      % hesaplar icin enlem deðerini bulur
    ustenl=fio(f+1);                    
    solboy=lamo(l);                     % hesaplar icin boylam deðerini bulur
    sagboy=lamo(l+1);
    k1=6371*sqrt(((altenl-fip(i))*ro)^2+(cos(altenl*ro)*(solboy-lamp(i))*ro)^2);     % kenar uzunluklarý
    k2=6371*sqrt(((ustenl-fip(i))*ro)^2+(cos(ustenl*ro)*(solboy-lamp(i))*ro)^2);
    k3=6371*sqrt(((ustenl-fip(i))*ro)^2+(cos(ustenl*ro)*(sagboy-lamp(i))*ro)^2);
    k4=6371*sqrt(((altenl-fip(i))*ro)^2+(cos(altenl*ro)*(sagboy-lamp(i))*ro)^2);
    N(i)=(grao(f,l)/k1+grao(f+1,l)/k2+grao(f+1,l+1)/k3+grao(f,l+1)/k4)/(1/k1+1/k2+1/k3+1/k4);          % ters agirlikli entp.
end
% 1 parametreli model
for i=1:ns
    A(i,1)=1;
    L(i)=geo(i)-N(i);
end

cont_A=A
cont_L=L

    N=A'*A;
    n=A'*L';
    Q=inv(N);
    x=Q*n;
    v=A*x-L';
    m0=sqrt((v'*v)/(ns-1));
% 4 parametreli model
for i=1:ns
    A4(i,1)=cos(fip(i)*ro)*cos(lamp(i)*ro);
    A4(i,2)=cos(fip(i)*ro)*sin(lamp(i)*ro);
    A4(i,3)=sin(fip(i)*ro);
    A4(i,4)=1;
end
    N4=A4'*A4;
    n4=A4'*L';
    Q4=inv(N4);
    x4=Q4*n4;
    v4=A4*x4-L';
    m04=sqrt((v4'*v4)/(ns-4))
 % 5 parametreli model
 for i=1:ns
   A5(i,1)=cos(fip(i)*ro)*cos(lamp(i)*ro);
   A5(i,2)=cos(fip(i)*ro)*sin(lamp(i)*ro);
   A5(i,3)=sin(fip(i)*ro);
   A5(i,4)=sin(fip(i)*ro)*sin(fip(i)*ro);
   A5(i,5)=1;
 end
    N5=A5'*A5;
    n5=A5'*L';
    Q5=pinv(N5);
    x5=Q5*n5;
    v5=A5*x5-L';
    m05=sqrt((v5'*v5)/(ns-5));
  % 7 parametreli model
  e=0.006694380023;
 for i=1:ns
   A7(i,1)=cos(fip(i)*ro)*cos(lamp(i)*ro);
   A7(i,2)=cos(fip(i)*ro)*sin(lamp(i)*ro);
   A7(i,3)=sin(fip(i)*ro);
   W(i)=sqrt(1-e*sin(fip(i)*ro)*sin(fip(i)*ro));
   A7(i,4)=cos(fip(i)*ro)*sin(fip(i)*ro)*cos(lamp(i)*ro)/W(i);
   A7(i,5)=cos(fip(i)*ro)*sin(fip(i)*ro)*sin(lamp(i)*ro)/W(i);
   A7(i,6)=sin(fip(i)*ro)*sin(fip(i)*ro)/W(i);
   A7(i,7)=1;
 end
    N7=A7'*A7;
    n7=A7'*L';
    Q7=pinv(N7);
    x7=Q7*n7;
    v7=A7*x7-L';
    m07=sqrt((v7'*v7)/(ns-7));
dosya=fopen('hibrit.txt','w');
secenek=4;
if(secenek==4)
    for i=1:nm;
        A4(i,1)=cos(fi(i)*ro)*cos(lam(i)*ro);
        A4(i,2)=cos(fi(i)*ro)*sin(lam(i)*ro);
        A4(i,3)=sin(fi(i)*ro);
        A4(i,4)=1;
        gra4(i)=gra(i)+A4(i,1)*x4(1)+A4(i,2)*x4(2)+A4(i,3)*x4(3)+A4(i,4)*x4(4);
         f=round((fi(i)-minfi)/artis+1);     % yeni koordinat sistemi icin hazirlik
         l=round((lam(i)-minlam)/artis+1);     
         fio(f)=fi(i);                       % verileri yerleþtir
         lamo(l)=lam(i);
         hybrid(f,l)=gra4(i);
         fprintf(dosya,'%f %f %f\n',fi(i),lam(i),hybrid(f,l));
    end
 end 
if(secenek==5)
 for i=1:nm;
        A5(i,1)=cos(fi(i)*ro)*cos(lam(i)*ro);
        A5(i,2)=cos(fi(i)*ro)*sin(lam(i)*ro);
        A5(i,3)=sin(fi(i)*ro);
        A5(i,4)=sin(fi(i)*ro)*sin(fi(i)*ro);
        A5(i,5)=1;
        gra5(i)=gra(i)+A5(i,1)*x5(1)+A5(i,2)*x5(2)+A5(i,3)*x5(3)+A5(i,4)*x5(4)+A5(i,5)*x5(5);
         f=round((fi(i)-minfi)/artis+1);     % yeni koordinat sistemi icin hazirlik
         l=round((lam(i)-minlam)/artis+1);     
         fio(f)=fi(i);                       % verileri yerleþtir
         lamo(l)=lam(i);
         hybrid(f,l)=gra5(i);
         fprintf(dosya,'%f %f %f\n',fi(i),lam(i),hybrid(f,l));
 end
end
 if (secenek==7)
  e=0.006694380023;
 for i=1:nm;
   A7(i,1)=cos(fi(i)*ro)*cos(lam(i)*ro);
   A7(i,2)=cos(fi(i)*ro)*sin(lam(i)*ro);
   A7(i,3)=sin(fi(i)*ro);
   W(i)=sqrt(1-e*sin(fi(i)*ro)*sin(fi(i)*ro));
   A7(i,4)=cos(fi(i)*ro)*sin(fi(i)*ro)*cos(lam(i)*ro)/W(i);
   A7(i,5)=cos(fi(i)*ro)*sin(fi(i)*ro)*sin(lam(i)*ro)/W(i);
   A7(i,6)=sin(fi(i)*ro)*sin(fi(i)*ro)/W(i);
   A7(i,7)=1;
   gra7(i)=gra(i)+A7(i,1)*x7(1)+A7(i,2)*x7(2)+A7(i,3)*x7(3)+A7(i,4)*x7(4)+A7(i,5)*x7(5)+A7(i,6)*x7(6)+A7(i,7)*x7(7);
   f=round((fi(i)-minfi)/artis+1);     % yeni koordinat sistemi icin hazirlik
   l=round((lam(i)-minlam)/artis+1);     
   fio(f)=fi(i);                       % verileri yerleþtir
   lamo(l)=lam(i);
   hybrid(f,l)=gra7(i);
   fprintf(dosya,'%f %f %f\n',fi(i),lam(i),hybrid(f,l));
 end
 end
fclose(dosya);
dosya=fopen('test.txt','r');
veri=fscanf(dosya,'%f',[3 inf]);
fclose(dosya);
fip =veri(1,:);
lamp=veri(2,:);  
geo =veri(3,:); 
ns  =length(geo);                       % gnss nokta sayisi
for i=1:ns
    f=floor((fip(i)-minfi)/artis+1);    % gnss noktasinin yerini belirler
    l=floor((lamp(i)-minlam)/artis+1);  
    altenl=fio(f);                      % hesaplar icin enlem deðerini bulur
    ustenl=fio(f+1);                    
    solboy=lamo(l);                     % hesaplar icin boylam deðerini bulur
    sagboy=lamo(l+1);
    k1=6371*sqrt(((altenl-fip(i))*ro)^2+(cos(altenl*ro)*(solboy-lamp(i))*ro)^2);                       % kenar uzunluklarý
    k2=6371*sqrt(((ustenl-fip(i))*ro)^2+(cos(ustenl*ro)*(solboy-lamp(i))*ro)^2);
    k3=6371*sqrt(((ustenl-fip(i))*ro)^2+(cos(ustenl*ro)*(sagboy-lamp(i))*ro)^2);
    k4=6371*sqrt(((altenl-fip(i))*ro)^2+(cos(altenl*ro)*(sagboy-lamp(i))*ro)^2);
    N(i)=(hybrid(f,l)/k1+hybrid(f+1,l)/k2+hybrid(f+1,l+1)/k3+hybrid(f,l+1)/k4)/(1/k1+1/k2+1/k3+1/k4); % ters agirlikli entp.
end
for i=1:ns
    A1(i,1)=1; 
    L2(i)=geo(i)-N(i);
end
N1=A1'*A1;
n1=A1'*L2';
Q1=pinv(N1);
x1=Q1*n1;
vv1=A1'*x1-L2;
m01=sqrt((vv1*vv1')/(ns-1));