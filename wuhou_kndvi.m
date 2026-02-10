clear
clc
file='D:\Z-data\test3\kndvi_clip\2023\2023001.tif';%任意一张图路径名称
[aa,R]=geotiffread(file);
info=geotiffinfo(file);
[m,n]=size(aa);
count=23; %数据量
doy=zeros(1,count);
data=zeros(m*n,count);
fileFolder=fullfile('D:\Z-data\test3\kndvi_clip\2023\'); %文件路径，注意需要所有目标数据在内，不能放入其他tif格式图像
dirOutput=dir(fullfile(fileFolder,'*.tif')); 
fileNames={dirOutput.name}';
k=1;
for i=1:count
        bz=importdata(['D:\Z-data\test3\kndvi_clip\2023\',fileNames{i}]);
        data(:,k)=reshape(bz,m*n,1);
        k=k+1;
        doy(1,i)=str2num(fileNames{i}(5:7)); 
end
data(data<0)=NaN;
sos=zeros(m,n)*NaN;
eos=zeros(m,n)*NaN;
warning('off','all')
xq=1:5:365;
for i=1:length(data)
% r=128;l=250;
% dex=(l-1)*m+r;
% for i=dex:dex
    bz2=data(i,:);
    if numel(bz2(bz2>0))>3
      i
      bz2=bz2';
      bz2=double(bz2*0.0001);
      x=doy(~isnan(bz2))';
      v=bz2(~isnan(bz2));
      v1=interp1(x,v,doy);
      vq = sgolayfilt(v1,3,9);  %sg滤波参数，可根据需求修改
      sgf=interp1(doy,vq,xq);
      if numel(sgf(sgf>0))>3
%       plot(xq,sgf,'-m.',x,v,'-bo');
          [pks,loc1] = max(sgf);  
          [min1,loc2]=min(sgf(1:loc1));
          thresh1=(pks-min1)*0.2+min1; %sos阈值0.2，可根据需求修改
          over1=sgf(loc2:loc1);
          over2=over1(over1>=thresh1);
          sos0=xq(sgf==over2(1));
          [min2,loc3]=min(sgf(loc1:end));
          thresh2=(pks-min2)*0.2+min2; %eos阈值0.2，可根据需求修改
          loc3=loc3+loc1-1;
          over3=sgf(loc1:loc3);
          over4=over3(over3>=thresh2);
          eos0=xq(sgf==over4(end));
          sos(i)=sos0(1);
          eos(i)=eos0(end);
          clearvars  sgf vq v1 bz2 pks loc1 min1 loc2 thresh1 over1 over2 sos0 min2 loc3 thresh2 over3 over4 eos0 x v
      end
    end 
end
filename = 'D:\Z-data\test3\result\sos\sos_2023.tif'; % 输出路径文件名称需要修改
geotiffwrite(filename, sos, R, 'GeoKeyDirectoryTag', info.GeoTIFFTags.GeoKeyDirectoryTag)
filename = 'D:\Z-data\test3\result\eos\eos_2023.tif'; % 输出路径文件名称需要修改
geotiffwrite(filename, eos, R, 'GeoKeyDirectoryTag', info.GeoTIFFTags.GeoKeyDirectoryTag)
