clear all
close all
clc
t = [0:0.001:10];
y = sin(pi*t).*exp(-0.3*t);
Event_DETM("clear");
for i = [1:length(t)]
    [a,b,c,d,e] = Event_DETM(y(i),t(i));
end
figure(1)
f = plot(b,c,'rs');
hold on;
plot(t,y,'r')
set(f,'markerfacecolor','r')
grid on;
box on;
figure(2)
g = plot(t,d);
grid on;
box on;
