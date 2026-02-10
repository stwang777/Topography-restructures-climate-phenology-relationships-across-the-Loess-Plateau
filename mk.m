clear;
clc;
[a,R]=geotiffread("D:\Z-data\test3\result\los\los_2001.tif");%先导入投影信息
info=geotiffinfo("D:\Z-data\test3\result\los\los_2001.tif");
[m,n]=size(a);
cd=2023-2001+1;%根据自己的数据时间跨度修改
datasum=zeros(m*n,cd)+NaN; 
p=1;
for year=2001:2023
    filename=['D:\Z-data\test3\result\los\los_',int2str(year),'.tif'];
    data=importdata(filename);
    data=reshape(data,m*n,1);
    datasum(:,p)=data; %
    p=p+1;
end
sresult=zeros(m,n)+NaN;
sresult = zeros(1, size(datasum, 1)); % 初始化sresult数组

for i = 1:size(datasum, 1)
    data = datasum(i, :);
    if min(data) > -1 % 根据自己的数据有效值修改，这里的有效值必须大于-1
        sgnsum = []; % 初始化sgnsum数组
        cd = size(data, 2); % 假设cd是列数，这里需要定义cd
        for k = 2:cd
            for j = 1:(k - 1)
                sgn = data(k) - data(j); % 计算两个元素之间的差
                if sgn > 0
                    sgn = 1;
                elseif sgn < 0
                    sgn = -1;
                else
                    sgn = 0;
                end
                sgnsum = [sgnsum, sgn]; % 将计算结果添加到sgnsum数组中
            end
        end
        add = sum(sgnsum); % 计算符号差异的总和
        sresult(i) = add; % 将总和存储在sresult数组的第i个位置
    end
end

vars=cd*(cd-1)*(2*cd+5)/18;
zc=zeros(m,n)+NaN;
sy=find(sresult==0);
zc(sy)=0;
sy=find(sresult>0);
zc(sy)=(sresult(sy)-1)./sqrt(vars);
sy=find(sresult<0);
zc(sy)=(sresult(sy)+1)./sqrt(vars);
geotiffwrite('D:\Z-data\test3\mk+sen\losmk.tif',zc,R,'GeoKeyDirectoryTag',info.GeoTIFFTags.GeoKeyDirectoryTag);
