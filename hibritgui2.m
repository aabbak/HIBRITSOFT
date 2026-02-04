function varargout = hibritgui2(varargin)
% HIBRITGUI2 MATLAB code for hibritgui2.fig
%      HIBRITGUI2, by itself, creates a new HIBRITGUI2 or raises the existing
%      singleton*.
%
%      H = HIBRITGUI2 returns the handle to a new HIBRITGUI2 or the handle to
%      the existing singleton*.
%
%      HIBRITGUI2('CALLBACK',hObject,eventData,handles,...) calls the local
%      function named CALLBACK in HIBRITGUI2.M with the given input arguments.
%
%      HIBRITGUI2('Property','Value',...) creates a new HIBRITGUI2 or raises the
%      existing singleton*.  Starting from the left, property value pairs are
%      applied to the GUI before hibritgui2_OpeningFcn gets called.  An
%      unrecognized property name or invalid value makes property application
%      stop.  All inputs are passed to hibritgui2_OpeningFcn via varargin.
%
%      *See GUI Options on GUIDE's Tools menu.  Choose "GUI allows only one
%      instance to run (singleton)".
%
% See also: GUIDE, GUIDATA, GUIHANDLES

% Edit the above text to modify the response to help hibritgui2

% Last Modified by GUIDE v2.5 10-Apr-2025 01:18:20

% Begin initialization code - DO NOT EDIT
gui_Singleton = 1;
gui_State = struct('gui_Name',       mfilename, ...
                   'gui_Singleton',  gui_Singleton, ...
                   'gui_OpeningFcn', @hibritgui2_OpeningFcn, ...
                   'gui_OutputFcn',  @hibritgui2_OutputFcn, ...
                   'gui_LayoutFcn',  [] , ...
                   'gui_Callback',   []);
if nargin && ischar(varargin{1})
    gui_State.gui_Callback = str2func(varargin{1});
end

if nargout
    [varargout{1:nargout}] = gui_mainfcn(gui_State, varargin{:});
else
    gui_mainfcn(gui_State, varargin{:});
end
% End initialization code - DO NOT EDIT


% --- Executes just before hibritgui2 is made visible.
function hibritgui2_OpeningFcn(hObject, eventdata, handles, varargin)
% This function has no output args, see OutputFcn.
% hObject    handle to figure
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)
% varargin   command line arguments to hibritgui2 (see VARARGIN)

% Choose default command line output for hibritgui2
handles.output = hObject;

% Update handles structure
guidata(hObject, handles);

% UIWAIT makes hibritgui2 wait for user response (see UIRESUME)
% uiwait(handles.figure1);


% --- Outputs from this function are returned to the command line.
function varargout = hibritgui2_OutputFcn(hObject, eventdata, handles) 
% varargout  cell array for returning output args (see VARARGOUT);
% hObject    handle to figure
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Get default command line output from handles structure
varargout{1} = handles.output;


% --- Executes on button press in pushbutton1.
function modeldosyasi=pushbutton1_Callback(hObject, eventdata, handles)
 [filexyzmodel,pathxyzmodel]=uigetfile('*.xyz')
 modeldosyasi=filexyzmodel;
 handles.modeldosyasi=modeldosyasi;
 guidata(hObject, handles);
 
% --- Executes on button press in pushbutton6.
function pushbutton6_Callback(hObject, eventdata, handles)

testdosyasi=handles.testdosyasi
 format long g
 dosya=fopen('test.txt','r');
 veri=fscanf(dosya,'%f',[3 inf])
% fclose(dosya);

fi = handles.fi
lam = handles.lam
gra = handles.gra
fio = handles.fio
lamo = handles.lamo
minfi = handles.minfi
minlam =handles.minlam
hybrid = handles.hybrid


% fi  =veri(1,:)
% lam =veri(2,:)  
% gra =veri(3,:)
artis=lam(2)-lam(1);            % grid araligini belirler
   
fip =veri(1,:);
lamp=veri(2,:);
geo =veri(3,:) ;
ns  =length(geo);                       % gnss nokta sayisi
ro=pi()/180;
nm=length(gra);                % modeldeki grid sayýsý
for i=1:nm
    f=round((fi(i)-minfi)/artis+1);     % yeni koordinat sistemi icin hazirlik
    l=round((lam(i)-minlam)/artis+1);     
    fio(f)=fi(i);                      % verileri yerleþtir
    lamo(l)=lam(i);
    grao(f,l)=gra(i);
  end

for i=1:ns
    f=floor((fip(i)-minfi)/artis+1);    % gnss noktasinin yerini belirler
    l=floor((lamp(i)-minlam)/artis+1);  
    altenl=fio(f);                      % hesaplar icin enlem deðerini bulur
    ustenl=fio(f+1);                    
    solboy=lamo(l);                     % hesaplar icin boylam deðerini bulur
    sagboy=lamo(l+1);
    k1=6371*sqrt(((altenl-fip(i))*ro)^2+(cos(altenl*ro)*(solboy-lamp(i))*ro)^2); % kenar uzunluklarý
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
    m01=sprintf('%1.4f',m01)
    set(handles.edit5,'String',num2str(m01))
    guidata(hObject,handles)
 
function edit5_Callback(hObject, eventdata, handles)
% hObject    handle to edit5 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)


% Hints: get(hObject,'String') returns contents of edit5 as text
%        str2double(get(hObject,'String')) returns contents of edit5 as a double



% --- Executes during object creation, after setting all properties.
function edit5_CreateFcn(hObject, eventdata, handles)
% hObject    handle to edit5 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    empty - handles not created until after all CreateFcns called

% Hint: edit controls usually have a white background on Windows.
%       See ISPC and COMPUTER.
if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor'))
    set(hObject,'BackgroundColor','white');
end

% --- Executes on button press in pushbutton5.
function pushbutton5_Callback(hObject, eventdata, handles)
   
secenek4 = handles.secenek4
secenek5 = handles.secenek5
secenek7 = handles.secenek7

x4 = handles.x4
x5 = handles.x5
x7 = handles.x7




% clear;                          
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
ns  =length(geo);  % gnss nokta sayisi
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

if secenek4==1 & secenek5==0 & secenek7==0
   dosya=fopen('hibritD.txt','w');
    for i=1:nm;
        A4(i,1)=cos(fi(i)*ro)*cos(lam(i)*ro);
        A4(i,2)=cos(fi(i)*ro)*sin(lam(i)*ro);
        A4(i,3)=sin(fi(i)*ro);
        A4(i,4)=1;
%      for z=1:ns
%         A(z,1)=1;
%         L(z)=geo(z)-N(z);
%      end
     
%         cont_A4 = A4
%         cont_L = L
%      
% %         N4=A4'*A4
% %         n4=A4'*L'
% %         Q4=inv(N4)
% %         x4=Q4*n4
%         cont_gra = gra(i)
%         cont_A4= A4
%         cont_x4=x4
        gra4(i)=gra(i)+A4(i,1)*x4(1)+A4(i,2)*x4(2)+A4(i,3)*x4(3)+A4(i,4)*x4(4);
         f=round((fi(i)-minfi)/artis+1);     % yeni koordinat sistemi icin hazirlik
         l=round((lam(i)-minlam)/artis+1);     
         fio(f)=fi(i);                       % verileri yerleþtir
         lamo(l)=lam(i);
         hybrid(f,l)=gra4(i);
         fprintf(dosya,'%f %f %f\n',fi(i),lam(i),hybrid(f,l));
    end
 
elseif  secenek4==0 & secenek5==1 & secenek7==0
 for i=1:nm;
        A5(i,1)=cos(fi(i)*ro)*cos(lam(i)*ro);
        A5(i,2)=cos(fi(i)*ro)*sin(lam(i)*ro);
        A5(i,3)=sin(fi(i)*ro);
        A5(i,4)=sin(fi(i)*ro)*sin(fi(i)*ro);
        A5(i,5)=1;
       %N5=A5'*A5;
       %n5=A5'*L';
       %Q5=pinv(N5);
       %x5=Q5*n5;
        gra5(i)=gra(i)+A5(i,1)*x5(1)+A5(i,2)*x5(2)+A5(i,3)*x5(3)+A5(i,4)*x5(4)+A5(i,5)*x5(5);
         f=round((fi(i)-minfi)/artis+1);     % yeni koordinat sistemi icin hazirlik
         l=round((lam(i)-minlam)/artis+1);     
         fio(f)=fi(i);                       % verileri yerleþtir
         lamo(l)=lam(i);
         hybrid(f,l)=gra5(i);
         fprintf(dosya,'%f %f %f\n',fi(i),lam(i),hybrid(f,l));
 end

elseif secenek4==0 & secenek5==0 & secenek7==1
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
   %N7=A7'*A7;
   %n7=A7'*L';
   %Q7=pinv(N7);
   %x7=Q7*n7;
   gra7(i)=gra(i)+A7(i,1)*x07(1)+A7(i,2)*x7(2)+A7(i,3)*x7(3)+A7(i,4)*x7(4)+A7(i,5)*x7(5)+A7(i,6)*x7(6)+A7(i,7)*x7(7);
   f=round((fi(i)-minfi)/artis+1);     % yeni koordinat sistemi icin hazirlik
   l=round((lam(i)-minlam)/artis+1);     
   fio(f)=fi(i);                       % verileri yerleþtir
   lamo(l)=lam(i);
   hybrid(f,l)=gra7(i);
   fprintf(dosya,'%f %f %f\n',fi(i),lam(i),hybrid(f,l));
 end
end
 
handles.hybrid = hybrid
guidata(hObject,handles)



fclose(dosya);

function edit4_Callback(hObject, eventdata, handles)
% hObject    handle to edit4 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hints: get(hObject,'String') returns contents of edit4 as text
%        str2double(get(hObject,'String')) returns contents of edit4 as a double


% --- Executes during object creation, after setting all properties.
function edit4_CreateFcn(hObject, eventdata, handles)
% hObject    handle to edit4 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    empty - handles not created until after all CreateFcns called

% Hint: edit controls usually have a white background on Windows.
%       See ISPC and COMPUTER.
if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor'))
    set(hObject,'BackgroundColor','white');
end



function edit1_Callback(hObject, eventdata, handles)
% hObject    handle to edit1 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hints: get(hObject,'String') returns contents of edit1 as text
%        str2double(get(hObject,'String')) returns contents of edit1 as a double


% --- Executes during object creation, after setting all properties.
function edit1_CreateFcn(hObject, eventdata, handles)
% hObject    handle to edit1 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    empty - handles not created until after all CreateFcns called

% Hint: edit controls usually have a white background on Windows.
%       See ISPC and COMPUTER.
if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor'))
    set(hObject,'BackgroundColor','white');
end



function edit2_Callback(hObject, eventdata, handles)
% hObject    handle to edit2 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hints: get(hObject,'String') returns contents of edit2 as text
%        str2double(get(hObject,'String')) returns contents of edit2 as a double


% --- Executes during object creation, after setting all properties.
function edit2_CreateFcn(hObject, eventdata, handles)
% hObject    handle to edit2 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    empty - handles not created until after all CreateFcns called

% Hint: edit controls usually have a white background on Windows.
%       See ISPC and COMPUTER.
if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor'))
    set(hObject,'BackgroundColor','white');
end



function edit3_Callback(hObject, eventdata, handles)
% hObject    handle to edit3 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hints: get(hObject,'String') returns contents of edit3 as text
%        str2double(get(hObject,'String')) returns contents of edit3 as a double


% --- Executes during object creation, after setting all properties.
function edit3_CreateFcn(hObject, eventdata, handles)
% hObject    handle to edit3 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    empty - handles not created until after all CreateFcns called

% Hint: edit controls usually have a white background on Windows.
%       See ISPC and COMPUTER.
if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor'))
    set(hObject,'BackgroundColor','white');
end


% --- Executes on button press in pushbutton4.
function pushbutton4_Callback(hObject, eventdata, handles)

modeldosyasi=handles.modeldosyasi
egitimdosyasi=handles.egitimdosyasi

% if modeldosyasi==1 & egitimdosyasi==0
     format long g   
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
% elseif modeldosyasi==0 & egitimdosyasi==1
    format long g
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
 
    N=A'*A;
    n=A'*L';
    Q=inv(N);
    x=Q*n;
    v=A*x-L';
    m0=sqrt((v'*v)/(ns-1));
    m0=sprintf('%1.4f',m0)
   set(handles.edit6,'String',num2str(m0)) 
   guidata(hObject,handles)
     
   %handles.x = x
   %guidata(hObject,handles)
   
% 4 parametreli model
for i=1:ns
    A4(i,1)=cos(fip(i)*ro)*cos(lamp(i)*ro);
    A4(i,2)=cos(fip(i)*ro)*sin(lamp(i)*ro);
    A4(i,3)=sin(fip(i)*ro);
    A4(i,4)=1;
   % L(i)=geo(i)-N(i);
   
end
    N4=A4'*A4;
    n4=A4'*L';
    Q4=inv(N4);
    x4=Q4*n4;
    v4=A4*x4-L';
    m04=sqrt((v4'*v4)/(ns-4))
    m04=sprintf('%1.4f',m04)
    set(handles.edit1,'String',num2str(m04)) 
   guidata(hObject,handles)
   
   handles.x4 = x4
   guidata(hObject,handles)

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
     m05=sprintf('%1.4f',m05)
    set(handles.edit2,'String',num2str(m05))
   guidata(hObject,handles)
    handles.x5 = x5
   guidata(hObject,handles)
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
    m07=sprintf('%1.4f',m07)
   % m07.handles=m07
   %m07=sprintf('%1.4f',m07(3))
   set(handles.edit3,'String',num2str(m07))
   guidata(hObject,handles)
    handles.x7 = x7
   guidata(hObject,handles)
   
   handles.fio = fio
   guidata(hObject,handles)
   
   handles.fi = fi ,
   guidata(hObject,handles)

   handles.lam = lam
   guidata(hObject,handles)

   handles.gra = gra 
   guidata(hObject,handles)
   
   handles.lamo = lamo
   guidata(hObject,handles)

   handles.minfi = minfi
   guidata(hObject,handles)
   
   handles.minlam = minlam
   guidata(hObject,handles)
   
   
   
   
% end

% --- Executes on button press in pushbutton3.
function testdosyasi=pushbutton3_Callback(hObject, eventdata, handles)
[filetxttest,pathtxttest]=uigetfile('*.txt')
 testdosyasi=filetxttest;
 handles.testdosyasi=testdosyasi;
 guidata(hObject, handles);

% --- Executes on button press in pushbutton2.
function egitimdosyasi=pushbutton2_Callback(hObject, eventdata, handles)
 [filetxtegitim,pathtxtegitim]=uigetfile('*.txt')
  egitimdosyasi=filetxtegitim;
  handles.egitimdosyasi=egitimdosyasi;
  guidata(hObject, handles);


% --- Executes during object creation, after setting all properties.
function text2_CreateFcn(hObject, eventdata, handles)
% hObject    handle to text2 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    empty - handles not created until after all CreateFcns called


% --- Executes on button press in radiobutton6.
function radiobutton6_Callback(hObject, eventdata, handles)

secenek4=get(handles.radiobutton8,'Value')
secenek5=get(handles.radiobutton6,'Value')
secenek7=get(handles.radiobutton7,'Value')

handles.secenek4=secenek4
guidata(hObject,handles)
handles.secenek5=secenek5
guidata(hObject,handles)
handles.secenek7=secenek7
guidata(hObject,handles)
% hObject    handle to radiobutton6 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hint: get(hObject,'Value') returns toggle state of radiobutton6


% --- Executes on button press in radiobutton7.
function radiobutton7_Callback(hObject, eventdata, handles)

secenek4=get(handles.radiobutton8,'Value')
secenek5=get(handles.radiobutton6,'Value')
secenek7=get(handles.radiobutton7,'Value')

handles.secenek4=secenek4
guidata(hObject,handles)
handles.secenek5=secenek5
guidata(hObject,handles)
handles.secenek7=secenek7
guidata(hObject,handles)

% hObject    handle to radiobutton7 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hint: get(hObject,'Value') returns toggle state of radiobutton7


% --- Executes on button press in radiobutton8.
function radiobutton8_Callback(hObject, eventdata, handles)
secenek4=get(handles.radiobutton8,'Value')
secenek5=get(handles.radiobutton6,'Value')
secenek7=get(handles.radiobutton7,'Value')

handles.secenek4=secenek4
guidata(hObject,handles)
handles.secenek5=secenek5
guidata(hObject,handles)
handles.secenek7=secenek7
guidata(hObject,handles)
% hObject    handle to radiobutton8 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hint: get(hObject,'Value') returns toggle state of radiobutton8



function edit6_Callback(hObject, eventdata, handles)
% hObject    handle to edit6 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hints: get(hObject,'String') returns contents of edit6 as text
%        str2double(get(hObject,'String')) returns contents of edit6 as a double


% --- Executes during object creation, after setting all properties.
function edit6_CreateFcn(hObject, eventdata, handles)
% hObject    handle to edit6 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    empty - handles not created until after all CreateFcns called

% Hint: edit controls usually have a white background on Windows.
%       See ISPC and COMPUTER.
if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor'))
    set(hObject,'BackgroundColor','white');
end
