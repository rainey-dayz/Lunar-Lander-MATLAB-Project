% MECE 117: INTRODUCTION RI PROGRAMMING FOR ENGINEERS
% HOPKINS R
% FINAL PROJECT: LUNAR LANDER


%% Instructions PLEASE READ BEFORE PLAYING

% BEFORE YOU START PLAYING ALL THESE SPOTS ARE ABLE TO LAND IN I BETA
% TESTED ALL OF THEM. IT YOU FLY INTO ANYWHERE ELSE THAN THE HIGHLIGHTED
% SPOTS THE GAME WILL END. TO BE ABLE TO WIN YOU MUIST LAND THE PLANE IN
% ONE OF THE SPOTS BEFORE THE FUEL RUNS OUT THE POINTS YOU WILL BE REWARDED 
% ARE UNDER THE PLATFORMS IN WHICH YOU ARE TO LAND ON. HAVE FUN PLAYING.TO
% CLOSE THE WINDOW HIT EXCAPE.

%% Clear Workspace, Command Window and Figure window

clear
clc
close all


%% Game Welcome Sentence
fprintf(" Welcome to Lunar Lander\n Your score is listed below\n Hope you did well\n")

%% Globalize Variables

global Xs Ys KeyID Run theta g f GM R h dt 

%% State Variables

KeyID = '';                % No key bindings set but the variable is stated                  
Run = true;                % Tell If the game is running or not
theta = 0;                 % Initial ship angle
T_max = 47000;             % Maximum Thrust                       
g = 1.62;                  % Lunar Surface Gravity
R = 1.738 * 10^6;          % Lunar Radius
GM = 4.903 * 10^12;        % Lunar orbital Parameter
f = 0;                     % Thrust
dt = 0.01;                 % Time increment
m_sp = 3.28 * 10^-4;       % The rate of fuel consumption
m_o = 6950;                % Empty mass of the ship
V_y = 0;                   % Y axis velocity
V_x = 0;                   % X axis Velocity
h = 80;                    % height
m_fuel = 2000;             % Initial amount of fuel
xMax = 128;                % Maximum X bound of the Game
xMin = 0;                  % Minimum X bound of the Game
yMax = 80;                 % Maximum Y bound of the Game
yMin = 0;                  % Minimum Y bound of the Game

%% Hill creation Data Values

% Using Matlab Arithematic to created values for x surf

xsurf = linspace(0,128,101);

% Y Values for height specification of each hill

ysurf = [20, 20, 20, 20, 16, 16, 20, 24, 28, 32, 36, 40, 40, 40, 40, 34, 39, 44, 49, 54, 54,...
    54, 54, 54, 54, 30, 30, 30, 30, 30, 30, 30, 30, 50, 50, 50, 50, 50, 50, 70, 60, 60, ...
    60, 60, 60, 60, 60, 60, 60, 70, 40, 40, 40, 40, 40, 35, 30, 25, 20, 15, 10, 10, 10, ...
    10, 10, 10, 10, 10, 10, 15, 20, 25, 25, 25, 25, 25, 25, 25, 25, 25, 25, 25, ...
    30, 35, 35, 35, 35, 35, 20, 20, 20, 20, 20, 40, 35, 35, 35, 35, 35, 35, 35];

%% Make the figure window using the screensize and customize

% Get screensize of the device

scrsz = get(0, "ScreenSize");

% Create Figure window

fig1 = figure("Position", scrsz, "Color", [0, 0, 0]);

% Create Axis

ax1 = axes("position", [0,0,1,1]);

% Call for hill creation function

hills_creation(xsurf,ysurf);

accessories();

% Set the bounds for the axis and turn the axis off

axis([0, 128, 0, 80])
axis manual
axis off


%% Create Ship


Xs = 1;
Ys = 50;

% Define Ship Shape

 ShipShape = [46.0, 44.0, 44.0, 43.5, 43.5, 44.5, 43.0, 40.0, 40.0, 43.0, 43.0, 43.0, 43.0...
              46.0, 49.0, 49.0, 52.0, 52.0, 49.0, 49.0, 49.0, 47.5, 48.5, 48.5, 48.0, 48.0, 46.0
               2.5, 2.5, 3.0, 3.0, 3.3, 3.3, 5.0, 3.0, 7.0, 9.0, 5.0, 9.0, 10.0...
              13.0, 10.0, 9.0, 7.0, 3.0, 5.0, 9.0, 5.0, 3.3, 3.3, 3.0, 3.0, 2.5, 2.5;];

 % The shipshape was mixed up so I swapped the axis then minused the
 % average

ShipShape(2,:) = ShipShape(2,:) - 7.75;
ShipShape(1,:) = ShipShape(1,:) - 46;

% Define Shipscale

Shipscale = 0.3;

% Put the Ship together

SHIP = Shipscale * ShipShape; 

% Patch the Ship

Ship_Patch = patch(SHIP(1,:)+Xs, SHIP(2,:)+Ys, "white");

%%  UI controls

thrustbox = uicontrol('Style', 'edit', 'String', "Thrust = "+ num2str(f, ' %4.1f'),...
   'BackgroundColor',[0,0,0],'ForegroundColor',[1,1,1],'FontName','consolas','Position', [1, 10, 100, 40],...
   'Enable', 'inactive');  % Shows the thrust

fuelbox = uicontrol('Style', 'edit', 'String', "Fuel = "+ num2str(m_fuel, ' %4.1f'),...
   'BackgroundColor',[0,0,0],'ForegroundColor',[1,1,1],'FontName','consolas','Position', [130, 10, 100, 40],...
    'Enable', 'inactive');  % Shows the fuel you have
ybox = uicontrol('Style', 'edit', 'String', "Amplitude = "+ num2str(Ys, ' %4.1f'),...
   'BackgroundColor',[0,0,0],'ForegroundColor',[1,1,1],'FontName','consolas','Position', [260, 10, 100, 40],...
    'Enable', 'inactive'); % Shows your position on the Y axis
xbox = uicontrol('Style', 'edit', 'String', "Position = "+ num2str(Xs, ' %4.1f'),...
   'BackgroundColor',[0,0,0],'ForegroundColor',[1,1,1],'FontName','consolas','Position', [390, 10, 100, 40],...
    'Enable', 'inactive'); % Shows your position on the X axis
angle = uicontrol('Style', 'edit', 'String', "Angle = "+ num2str(theta, ' %4d'),...
   'BackgroundColor',[0,0,0],'ForegroundColor',[1,1,1],'FontName','consolas','Position', [520, 10, 100, 40],...
    'Enable', 'inactive'); % Shows the angle your moving at; the angle of your thrust


%% Keyboard Controls

% To be able to get Keyboard Controls

set(fig1, 'KeyPressFcn', @KeyDownListener)

Run = true;
dt = 0.001;
theta=-0;

while Run == true

    % Call function [a_y, a_x, V_x, V_y, Xs, Ys,m_fuel] = physics(m_o, T_max, m_sp, V_x, V_y, Xs, Ys,m_fuel, xMax, xMin, yMax, yMin)

    [a_y, a_x, V_x, V_y, Xs, Ys,m_fuel] = physics(m_o, T_max, m_sp, V_x, V_y, Xs, Ys,m_fuel, xMax, xMin, yMax, yMin);

    % To help the ship rotate

    ShipRtnMx = [ cosd(theta), sind(theta); ...
                -sind(theta), cosd(theta) ];
    SHIP_R = ShipRtnMx * SHIP;
    set(Ship_Patch, "XData", SHIP_R(1,:)+Xs, "YData", SHIP_R(2,:)+Ys)

    % Live updates from UI controls

    set(thrustbox,'String', "Thrust = "+ num2str(f, ' %4.1f'))
    set(fuelbox,'String',"Fuel = "+ num2str(m_fuel, ' %4.1f'))
    set(ybox,'String',"Amplitude = " + num2str(Ys, ' %4.1f'))
    set(xbox,'String',"Position = " + num2str(Xs, ' %4.1f'))
    set(angle,'String',"Angle = " + num2str(theta, ' %4d'))

%% Gameplay and Surfaces 

% If statement to check if there is Fuel left in the Spaceship

 if m_fuel <= 0

         Run = false;
        
        % Game Over Box 
        rectangle('Position',[32,23,60,40],'FaceColor',[0,0,0],'EdgeColor',[1,1,1])
        
        text(61,56, "\langle GAMEOVER \rangle", 'HorizontalAlignment','center','Color',[1,1,1],...
              'FontName', 'consolas','FontSize',30)
        text(61,47, " \langle \oplus \cap \oplus \rangle ", 'HorizontalAlignment','center','Color',[1,1,1],...
              'FontName', 'consolas','FontSize',20)
        text(61,39, "you ran out of fuel, oh no.... ", 'HorizontalAlignment','center','Color',[1,1,1],...
              'FontName', 'consolas','FontSize',20)
        text(61,32, "you lose the game", 'HorizontalAlignment','center','Color',[1,1,1],...
              'FontName', 'consolas','FontSize',20)
        disp("You have unfortunately lost.")
end
    
 % This is looking for surface collision between the hills and the spaceship

    y_touch = interp1(xsurf,ysurf,Xs);
    
    if Ys <= y_touch + 1.5
        Run = false;
        if y_touch == 20 && (0 <= Xs) && (Xs <= 3.0)

           rectangle('Position',[6.5,13,15,25],'FaceColor',[0,0,0],'EdgeColor',[1,1,1])

           Ship_Patch = patch(SHIP(1,:)+Xs, SHIP(2,:)+Ys, 'green');
           
           text(14,36, "\bf Did you play?", 'HorizontalAlignment','center','Color',[1,1,1],...
              'FontName', 'consolas','FontSize',12)
           text(14,32, "If you did umm", 'HorizontalAlignment','center','Color',[1,1,1],...
              'FontName', 'consolas','FontSize',12)
           text(14,29, "BETTER LUCK", 'HorizontalAlignment','center','Color',[1,1,1],...
              'FontName', 'consolas','FontSize',12)
           text(14,27, "NEXT TIME", 'HorizontalAlignment','center','Color',[1,1,1],...
              'FontName', 'consolas','FontSize',12)
           text(14,23, "\it..I guess", 'HorizontalAlignment','center','Color',[1,1,1],...
              'FontName', 'consolas','FontSize',12)
           text(14,20, " 1\diamondsuit ", 'HorizontalAlignment','center','Color',"#B9FBC0",...
              'FontName', 'consolas','FontSize',15)
           text(14,16, " \langle \otimes \cap \otimes \rangle ", 'HorizontalAlignment','center','Color',[1,1,1],...
              'FontName', 'consolas','FontSize',12)
           disp("You have scored ♦ , try again next time..")

        elseif y_touch == 40 && (14.08 <= Xs) && (Xs <= 17.8)

            rectangle('Position',[20,22,16,28],'FaceColor',[0,0,0],'EdgeColor',[1,1,1])

            Ship_Patch = patch(SHIP(1,:)+Xs, SHIP(2,:)+Ys, 'blue');

            text(27.5,48, " \bf!!KUDOS TO YOU!!", 'HorizontalAlignment','center','Color',[1,1,1],...
                 'FontName', 'consolas','FontSize',12)
            text(27.5,44, " \bf \diamondsuitYOU'VE REACH PLATFORM 2\diamondsuit", 'HorizontalAlignment','center','Color',[1,1,1],...
                 'FontName', 'consolas','FontSize',7.6)
            text(27.5,40, " This platform is hard ", 'HorizontalAlignment','center','Color',[1,1,1],...
                 'FontName', 'consolas','FontSize',9)
            text(27.5,36, " But not the hardest", 'HorizontalAlignment','center','Color',[1,1,1],...
                 'FontName', 'consolas','FontSize',9)
            text(27.5,32, " I'll award you...", 'HorizontalAlignment','center','Color',[1,1,1],...
                 'FontName', 'consolas','FontSize',9)
            text(27.5,29, " 4\diamondsuit ", 'HorizontalAlignment','center','Color',"#90DBFA",...
                 'FontName', 'consolas','FontSize',15)
            text(27.5,25, " \langle \cap \cup \cap \rangle", 'HorizontalAlignment','center','Color',[1,1,1],...
                 'FontName', 'consolas','FontSize',12)
            disp("You have scored ♦♦♦♦ , Not Bad.")
        
        elseif y_touch == 54 && (23.04 <= Xs) && (Xs <= 30.7)

             rectangle('Position',[32,35,16,28],'FaceColor',[0,0,0],'EdgeColor',[1,1,1])

             Ship_Patch = patch(SHIP(1,:)+Xs, SHIP(2,:)+Ys, 'green');

             text(40,60, "\bfPlatform 3", 'HorizontalAlignment','center','Color',[1,1,1],...
                 'FontName', 'consolas','FontSize',12)
             text(40,58, "\bfTOO EASY!!", 'HorizontalAlignment','center','Color',[1,1,1],...
                 'FontName', 'consolas','FontSize',12)
             text(40,54, "Aim Higher", 'HorizontalAlignment','center','Color',[1,1,1],...
                 'FontName', 'consolas','FontSize',12)
             text(40,52, "Next Time ", 'HorizontalAlignment','center','Color',[1,1,1],...
                 'FontName', 'consolas','FontSize',12)
             text(40,50, " More Heart = ", 'HorizontalAlignment','center','Color',[1,1,1],...
                 'FontName', 'consolas','FontSize',11)
             text(40,48, " = Higher Score ", 'HorizontalAlignment','center','Color',[1,1,1],...
                 'FontName', 'consolas','FontSize',11)
             text(40,44, "2\diamondsuit", 'HorizontalAlignment','center','Color',"#98F5E1",...
                 'FontName', 'consolas','FontSize',14)
             text(40,40, " \langle \sigma \ldots \sigma \rangle", 'HorizontalAlignment','center','Color',[1,1,1],...
                 'FontName', 'consolas','FontSize',12)
             disp("You have scored ♦♦ , Keep Working On It")

        elseif y_touch == 30 && (32 <= Xs) && (Xs <= 40.8)

               rectangle('Position',[43,10,16,28],'FaceColor',[0,0,0],'EdgeColor',[1,1,1])

               Ship_Patch = patch(SHIP(1,:)+Xs, SHIP(2,:)+Ys, 'magenta');
    
               text(51,35, "\bfGREAT JOB!", 'HorizontalAlignment','center','Color',[1,1,1],...
                    'FontName', 'consolas','FontSize',12)
               text(51,30, "This platform is", 'HorizontalAlignment','center','Color',[1,1,1],...
                    'FontName', 'consolas','FontSize',12)
               text(51,27, "Not the easiest", 'HorizontalAlignment','center','Color',[1,1,1],...
                    'FontName', 'consolas','FontSize',12)
               text(51,24, "I'll give you...", 'HorizontalAlignment','center','Color',[1,1,1],...
                    'FontName', 'consolas','FontSize',12)
               text(51,18, " 6\diamondsuit ", 'HorizontalAlignment','center','Color',"#CFBAF0",...
                    'FontName', 'consolas','FontSize',15)
               text(51,13, " \langle \nabla \cup \nabla \rangle ", 'HorizontalAlignment','center','Color',[1,1,1],...
                    'FontName', 'consolas','FontSize',15)
               disp("You have scored ♦♦♦♦♦♦ , Great Work!!")

        elseif y_touch == 50 && (42.24 <= Xs) && (Xs <= 48.60)
            
            rectangle('Position',[50,30,16,28],'FaceColor',[0,0,0],'EdgeColor',[1,1,1])

             Ship_Patch = patch(SHIP(1,:)+Xs, SHIP(2,:)+Ys, 'blue');

            text(58,55, "\bfEXCELLENT WORK!", 'HorizontalAlignment','center','Color',[1,1,1],...
                 'FontName', 'consolas','FontSize',12)
            text(58,50, "You almost crossed hill", 'HorizontalAlignment','center','Color',[1,1,1],...
                 'FontName', 'consolas','FontSize',8.8)
            text(58,47, "So close buit so far", 'HorizontalAlignment','center','Color',[1,1,1],...
                 'FontName', 'consolas','FontSize',9.5)
            text(58,44, "I'll reward you..", 'HorizontalAlignment','center','Color',[1,1,1],...
                 'FontName', 'consolas','FontSize',10)
            text(58,40, " 3\diamondsuit ", 'HorizontalAlignment','center','Color',"#8EECF5",...
                 'FontName', 'consolas','FontSize',15)
            text(58,35, " \langle \o \ldots \o \rangle ", 'HorizontalAlignment','center','Color',[1,1,1],...
                 'FontName', 'consolas','FontSize',15)
            disp("You have scored ♦♦♦, Don't Give Up Yet!!")

        elseif y_touch == 60 && (51.20 <= Xs) && (Xs <= 61.40)

             rectangle('Position',[65,40,16,28],'FaceColor',[0,0,0],'EdgeColor',[1,1,1])

             Ship_Patch = patch(SHIP(1,:)+Xs, SHIP(2,:)+Ys, 'magenta');

             text(73.1,66, "\bfIN THE MOUNTAIN!", 'HorizontalAlignment','center','Color',[1,1,1],...
                  'FontName', 'consolas','FontSize',12)
             text(73.1,62, "You have traversed", 'HorizontalAlignment','center','Color',[1,1,1],...
                  'FontName', 'consolas','FontSize',10)
             text(73.1,60, "the terrain and", 'HorizontalAlignment','center','Color',[1,1,1],...
                  'FontName', 'consolas','FontSize',10)
             text(73.1,58, "made it to the peak", 'HorizontalAlignment','center','Color',[1,1,1],...
                  'FontName', 'consolas','FontSize',10)
             text(73.1,56, "for this", 'HorizontalAlignment','center','Color',[1,1,1],...
                  'FontName', 'consolas','FontSize',10)
             text(73.1,54, "I'll reward you....", 'HorizontalAlignment','center','Color',[1,1,1],...
                  'FontName', 'consolas','FontSize',10)
             text(73.1,49, " 8\diamondsuit ", 'HorizontalAlignment','center','Color',"#FFCFD2",...
                  'FontName', 'consolas','FontSize',15)
             text(73.1,44, " \langle \wedge \cup \wedge \rangle ", 'HorizontalAlignment','center','Color',[1,1,1],...
                  'FontName', 'consolas','FontSize',15)
             disp("You have scored ♦♦♦♦♦♦♦♦, STUNNING!!")

        elseif y_touch == 40 && (64 <= Xs) && (Xs <= 69.10)

              rectangle('Position',[70,20,16,28],'FaceColor',[0,0,0],'EdgeColor',[1,1,1]) 

              Ship_Patch = patch(SHIP(1,:)+Xs, SHIP(2,:)+Ys, 'yellow');

              text(78.2,45, "\bfYOU'RE SKILLED!!", 'HorizontalAlignment','center','Color',[1,1,1],...
                   'FontName', 'consolas','FontSize',12)
              text(78.2,40, "Many can't get here", 'HorizontalAlignment','center','Color',[1,1,1],...
                   'FontName', 'consolas','FontSize',10)
              text(78.2,37, "But you did", 'HorizontalAlignment','center','Color',[1,1,1],...
                   'FontName', 'consolas','FontSize',10)
              text(78.2,34, "I'll give you", 'HorizontalAlignment','center','Color',[1,1,1],...
                   'FontName', 'consolas','FontSize',10)
              text(78.2,29, "9\diamondsuit", 'HorizontalAlignment','center','Color',"#FDE4CF",...
                   'FontName', 'consolas','FontSize',15)
              text(78.2,24, " \langle \omega \cup \omega \rangle ", 'HorizontalAlignment','center','Color',[1,1,1],...
                   'FontName', 'consolas','FontSize',12)
              disp("You have scored ♦♦♦♦♦♦♦♦♦, ASTONISHING!!")

        elseif y_touch == 10 && (76.8 <= Xs) && (Xs <= 85.76)

            rectangle('Position',[90,5,16,28],'FaceColor',[0,0,0],'EdgeColor',[1,1,1])

            Ship_Patch = patch(SHIP(1,:)+Xs, SHIP(2,:)+Ys, 'magenta');
            
            text(98,30, "\bf!Lowest Point!", 'HorizontalAlignment','center','Color',[1,1,1],...
                  'FontName', 'consolas','FontSize',12)
            text(98,25, "You have successfully", 'HorizontalAlignment','center','Color',[1,1,1],...
                  'FontName', 'consolas','FontSize',9)
            text(98,22, "reached the depths of ", 'HorizontalAlignment','center','Color',[1,1,1],...
                  'FontName', 'consolas','FontSize',9)
            text(98,19, "the Lunar Surface ", 'HorizontalAlignment','center','Color',[1,1,1],...
                  'FontName', 'consolas','FontSize',9)
            text(98,16, "I'll give you.. ", 'HorizontalAlignment','center','Color',[1,1,1],...
                  'FontName', 'consolas','FontSize',9)
            text(98,12, "7\diamondsuit", 'HorizontalAlignment','center','Color',"#F1C0EB",...
                  'FontName', 'consolas','FontSize',15)
            text(98,8, " \langle \approx \ldots \approx \rangle ", 'HorizontalAlignment','center','Color',[1,1,1],...
                  'FontName', 'consolas','FontSize',12)
            disp("You have scored ♦♦♦♦♦♦♦, Good Job")


        elseif y_touch == 25 && (90.88 <= Xs) && (Xs <= 103.60)

            rectangle('Position',[105,10,16,28],'FaceColor',[0,0,0],'EdgeColor',[1,1,1])

            Ship_Patch = patch(SHIP(1,:)+Xs, SHIP(2,:)+Ys, 'blue');
            
            text(113,35, "\bf Easiest Point", 'HorizontalAlignment','center','Color',[1,1,1],...
                 'FontName', 'consolas','FontSize',12)
            text(113,33, "\bf On The East", 'HorizontalAlignment','center','Color',[1,1,1],...
                 'FontName', 'consolas','FontSize',12)
            text(113,29, "this point doesn't", 'HorizontalAlignment','center','Color',[1,1,1],...
                 'FontName', 'consolas','FontSize',10)
            text(113,27, "pose much of ", 'HorizontalAlignment','center','Color',[1,1,1],...
                 'FontName', 'consolas','FontSize',10)
            text(113,25, "a challenge", 'HorizontalAlignment','center','Color',[1,1,1],...
                 'FontName', 'consolas','FontSize',10)
            text(113,23, "I'll give you..", 'HorizontalAlignment','center','Color',[1,1,1],...
                 'FontName', 'consolas','FontSize',10)
            text(113,18.5, "5\diamondsuit", 'HorizontalAlignment','center','Color',"#A3C4F3",...
                 'FontName', 'consolas','FontSize',15)
            text(113,14, "\langle \sigma \neg \sigma \rangle", 'HorizontalAlignment','center','Color',[1,1,1],...
                 'FontName', 'consolas','FontSize',12)
            disp("You have scored ♦♦♦♦♦, Keep it up")

        elseif y_touch == 35 && (106.24 <= Xs) && (Xs <= 111.30)

            rectangle('Position',[88,15,16,28],'FaceColor',[0,0,0],'EdgeColor',[1,1,1])

             Ship_Patch = patch(SHIP(1,:)+Xs, SHIP(2,:)+Ys, 'magenta');

            text(96,40, "\bf!Not Bad!", 'HorizontalAlignment','center','Color',[1,1,1],...
                 'FontName', 'consolas','FontSize',12)
            text(96,35, "This is a small hill", 'HorizontalAlignment','center','Color',[1,1,1],...
                 'FontName', 'consolas','FontSize',10)
            text(96,33, " very difficult ", 'HorizontalAlignment','center','Color',[1,1,1],...
                 'FontName', 'consolas','FontSize',10)
            text(96,31, " to land on ", 'HorizontalAlignment','center','Color',[1,1,1],...
                 'FontName', 'consolas','FontSize',10)
            text(96,29, " I'll give you..", 'HorizontalAlignment','center','Color',[1,1,1],...
                 'FontName', 'consolas','FontSize',10)
            text(96,24, "6\diamondsuit", 'HorizontalAlignment','center','Color',"#CFBAF0",...
                 'FontName', 'consolas','FontSize',15)
            text(96,19, "\langle \omega \cup \omega \rangle", 'HorizontalAlignment','center','Color',[1,1,1],...
                 'FontName', 'consolas','FontSize',12)
             disp("You have scored ♦♦♦♦♦♦, Amazing")


        elseif y_touch == 20 && (112.64 <= Xs) && (Xs <= 117.70)

            rectangle('Position',[95,10,16,28],'FaceColor',[0,0,0],'EdgeColor',[1,1,1])

            Ship_Patch = patch(SHIP(1,:)+Xs, SHIP(2,:)+Ys, 'yellow');

            text(103,35, "\bf!MISSION", 'HorizontalAlignment','center','Color',[1,1,1],...
                 'FontName', 'consolas','FontSize',12)
            text(103,33, "\bfIMPOSSIBLE!", 'HorizontalAlignment','center','Color',[1,1,1],...
                 'FontName', 'consolas','FontSize',12)
            text(103,29, "You have to be a pro", 'HorizontalAlignment','center','Color',[1,1,1],...
                 'FontName', 'consolas','FontSize',10)
            text(103,27, "at this game to ", 'HorizontalAlignment','center','Color',[1,1,1],...
                 'FontName', 'consolas','FontSize',10)
            text(103,25, "land here", 'HorizontalAlignment','center','Color',[1,1,1],...
                 'FontName', 'consolas','FontSize',10)
            text(103,23, "10 out of 10", 'HorizontalAlignment','center','Color',[1,1,1],...
                 'FontName', 'consolas','FontSize',10)
            text(103,19, "10\diamondsuit", 'HorizontalAlignment','center','Color',"#FBF8CC",...
                 'FontName', 'consolas','FontSize',12)
            text(103,14, "\langle \circ \o \circ \rangle", 'HorizontalAlignment','center','Color',[1,1,1],...
                 'FontName', 'consolas','FontSize',12)
            disp("You have scored ♦♦♦♦♦♦♦♦♦♦, You're a Pro")

        elseif y_touch == 35 && (120.32 <= Xs) && (Xs <= 128)

            rectangle('Position',[101,18,16,28],'FaceColor',[0,0,0],'EdgeColor',[1,1,1])

            Ship_Patch = patch(SHIP(1,:)+Xs, SHIP(2,:)+Ys, 'blue');
            
            text(109,44, "\bfEND OF THE LINE!", 'HorizontalAlignment','center','Color',[1,1,1],...
                 'FontName', 'consolas','FontSize',9)
            text(109,40, "If you made it", 'HorizontalAlignment','center','Color',[1,1,1],...
                 'FontName', 'consolas','FontSize',9)
            text(109,38, "this far intentionally", 'HorizontalAlignment','center','Color',[1,1,1],...
                 'FontName', 'consolas','FontSize',9)
            text(109,36, "Good job because", 'HorizontalAlignment','center','Color',[1,1,1],...
                 'FontName', 'consolas','FontSize',9)
            text(109,34, "either the bounds would", 'HorizontalAlignment','center','Color',[1,1,1],...
                 'FontName', 'consolas','FontSize',9)
            text(109,32, "have landed you here", 'HorizontalAlignment','center','Color',[1,1,1],...
                 'FontName', 'consolas','FontSize',9)
            text(109,30, "or you would have lost", 'HorizontalAlignment','center','Color',[1,1,1],...
                 'FontName', 'consolas','FontSize',9)
            text(109,28, "on hard mode", 'HorizontalAlignment','center','Color',[1,1,1],...
                 'FontName', 'consolas','FontSize',9)
            text(109,26, "Here is..", 'HorizontalAlignment','center','Color',[1,1,1],...
                 'FontName', 'consolas','FontSize',9)
            text(109,23, " 5\diamondsuit ", 'HorizontalAlignment','center','Color',"#A3C4F3",...
                 'FontName', 'consolas','FontSize',15)
            text(109,20.5, " \langle \bullet \ldots \bullet \rangle ", 'HorizontalAlignment','center','Color',[1,1,1],...
                 'FontName', 'consolas','FontSize',12)
            disp("You have scored ♦♦♦♦♦, Keep it up")

        else

         rectangle('Position',[32,23,60,40],'FaceColor',[0,0,0],'EdgeColor',[1,1,1])
        
         text(61,56, "\langle GAMEOVER \rangle", 'HorizontalAlignment','center','Color',[1,1,1],...
              'FontName', 'consolas','FontSize',30)
         text(61,47, " \langle \oplus \cap \oplus \rangle ", 'HorizontalAlignment','center','Color',[1,1,1],...
              'FontName', 'consolas','FontSize',20)
         text(61,39, "you lose the game and ", 'HorizontalAlignment','center','Color',[1,1,1],...
              'FontName', 'consolas','FontSize',20)
         text(61,32, "you crashed your ship, oh no.... ", 'HorizontalAlignment','center','Color',[1,1,1],...
              'FontName', 'consolas','FontSize',20)
         disp("You have unfortunately lost.")

        end

    end



   pause(dt)

end




%% FUNCTION DEFINITIONS

%% Background Accessories

function accessories()

%% Small Stars
rectangle('Position',[1,78,0.2,0.2],'FaceColor',[1,1,1],'EdgeColor',[1,1,1])
rectangle('Position',[2,30,0.2,0.2],'FaceColor',[1,1,1],'EdgeColor',[1,1,1])
rectangle('Position',[10,60,0.2,0.2],'FaceColor',[1,1,1],'EdgeColor',[1,1,1])
rectangle('Position',[20,70,0.2,0.2],'FaceColor',[1,1,1],'EdgeColor',[1,1,1])
rectangle('Position',[35,56,0.2,0.2],'FaceColor',[1,1,1],'EdgeColor',[1,1,1])
rectangle('Position',[37,74,0.2,0.2],'FaceColor',[1,1,1],'EdgeColor',[1,1,1])
rectangle('Position',[57,75,0.2,0.2],'FaceColor',[1,1,1],'EdgeColor',[1,1,1])
rectangle('Position',[67,60,0.2,0.2],'FaceColor',[1,1,1],'EdgeColor',[1,1,1])
rectangle('Position',[76,30,0.2,0.2],'FaceColor',[1,1,1],'EdgeColor',[1,1,1])
rectangle('Position',[81,54,0.2,0.2],'FaceColor',[1,1,1],'EdgeColor',[1,1,1])
rectangle('Position',[95,62,0.2,0.2],'FaceColor',[1,1,1],'EdgeColor',[1,1,1])
rectangle('Position',[100,40,0.2,0.2],'FaceColor',[1,1,1],'EdgeColor',[1,1,1])
rectangle('Position',[113,73,0.2,0.2],'FaceColor',[1,1,1],'EdgeColor',[1,1,1])
rectangle('Position',[121,54,0.2,0.2],'FaceColor',[1,1,1],'EdgeColor',[1,1,1])

%% Medium Stars

rectangle('Position',[3,70,0.5,0.5],'FaceColor',"#CECECE",'EdgeColor',[1,1,1])
rectangle('Position',[3,71,0.5,0.5],'FaceColor',[1,1,1],'EdgeColor',[1,1,1])
rectangle('Position',[3,69,0.5,0.5],'FaceColor',[1,1,1],'EdgeColor',[1,1,1])
rectangle('Position',[2,70,0.5,0.5],'FaceColor',[1,1,1],'EdgeColor',[1,1,1])
rectangle('Position',[4,70,0.5,0.5],'FaceColor',[1,1,1],'EdgeColor',[1,1,1])

rectangle('Position',[43,61,0.5,0.5],'FaceColor',"#CECECE",'EdgeColor',[1,1,1])
rectangle('Position',[43,62,0.5,0.5],'FaceColor',[1,1,1],'EdgeColor',[1,1,1])
rectangle('Position',[43,60,0.5,0.5],'FaceColor',[1,1,1],'EdgeColor',[1,1,1])
rectangle('Position',[42,61,0.5,0.5],'FaceColor',[1,1,1],'EdgeColor',[1,1,1])
rectangle('Position',[44,61,0.5,0.5],'FaceColor',[1,1,1],'EdgeColor',[1,1,1])

rectangle('Position',[80,75,0.5,0.5],'FaceColor',"#CECECE",'EdgeColor',[1,1,1])
rectangle('Position',[80,76,0.5,0.5],'FaceColor',[1,1,1],'EdgeColor',[1,1,1])
rectangle('Position',[80,74,0.5,0.5],'FaceColor',[1,1,1],'EdgeColor',[1,1,1])
rectangle('Position',[79,75,0.5,0.5],'FaceColor',[1,1,1],'EdgeColor',[1,1,1])
rectangle('Position',[81,75,0.5,0.5],'FaceColor',[1,1,1],'EdgeColor',[1,1,1])

rectangle('Position',[109,53,0.5,0.5],'FaceColor',"#CECECE",'EdgeColor',[1,1,1])
rectangle('Position',[109,54,0.5,0.5],'FaceColor',[1,1,1],'EdgeColor',[1,1,1])
rectangle('Position',[109,52,0.5,0.5],'FaceColor',[1,1,1],'EdgeColor',[1,1,1])
rectangle('Position',[108,53,0.5,0.5],'FaceColor',[1,1,1],'EdgeColor',[1,1,1])
rectangle('Position',[110,53,0.5,0.5],'FaceColor',[1,1,1],'EdgeColor',[1,1,1])

%% Line Stars

line([15,16],[50,52],'Color',[1,1,1],'linewidth',0.5);
line([16,15],[50,52],'Color',[1,1,1],'linewidth',0.5);
line([15.5,15.5],[50,52],'Color',[1,1,1],'linewidth',0.5);
line([14.5,16.5],[50.5,51.5],'Color',[1,1,1],'linewidth',0.5);
line([16.5,14.5],[50.5,51.5],'Color',[1,1,1],'linewidth',0.5);
line([14.5,16.5],[51,51],'Color',[1,1,1],'linewidth',0.5);

line([85,86],[40,42],'Color',[1,1,1],'linewidth',0.5);
line([86,85],[40,42],'Color',[1,1,1],'linewidth',0.5);
line([85.5,85.5],[40,42],'Color',[1,1,1],'linewidth',0.5);
line([84.5,86.5],[40.5,41.5],'Color',[1,1,1],'linewidth',0.5);
line([86.5,84.5],[40.5,41.5],'Color',[1,1,1],'linewidth',0.5);
line([84.5,86.5],[41,41],'Color',[1,1,1],'linewidth',0.5);

%% Moon and It's Shadows

rectangle('Position',[108,65,30,31],'FaceColor',"#E8E8E8",'EdgeColor',"#E8E8E8",'Curvature',[1 1])
rectangle('Position',[112.5,72,6,7],'FaceColor',"#CECECE",'EdgeColor',"#E8E8E8",'Curvature',[1 1])
rectangle('Position',[113,72,6,7],'FaceColor',"#DFDEDE",'EdgeColor',"#E8E8E8",'Curvature',[1 1])
rectangle('Position',[123.5,68,4.5,5],'FaceColor',"#CECECE",'EdgeColor',"#E8E8E8",'Curvature',[1 1])
rectangle('Position',[124,68,4.5,5],'FaceColor',"#DFDEDE",'EdgeColor',"#E8E8E8",'Curvature',[1 1])

%% SCREEN TEXT

text(2,18, " 1\diamondsuit ", 'HorizontalAlignment','center','Color',"#B9FBC0",...
    'FontName', 'consolas','FontSize',15)
text(16,38, " 4\diamondsuit ", 'HorizontalAlignment','center','Color',"#90DBF4",...
    'FontName', 'consolas','FontSize',15)
text(27.5,52, " 2\diamondsuit ", 'HorizontalAlignment','center','Color',"#98F5E1",...
    'FontName', 'consolas','FontSize',15)
text(36,28, " 6\diamondsuit ", 'HorizontalAlignment','center','Color',"#CFBAF0",...
    'FontName', 'consolas','FontSize',15)
text(46,48, " 3\diamondsuit ", 'HorizontalAlignment','center','Color',"#BEECF5",...
    'FontName', 'consolas','FontSize',15)
text(56,58, " 8\diamondsuit ", 'HorizontalAlignment','center','Color',"#FFCFD2",...
    'FontName', 'consolas','FontSize',15)
text(67,38, " 9\diamondsuit ", 'HorizontalAlignment','center','Color',"#FDE4CF",...
    'FontName', 'consolas','FontSize',15)
text(82,8, " 7\diamondsuit ", 'HorizontalAlignment','center','Color',"#F1C0EB",...
    'FontName', 'consolas','FontSize',15)
text(97.5,23, " 5\diamondsuit ", 'HorizontalAlignment','center','Color',"#A3C4F3",...
    'FontName', 'consolas','FontSize',15)
text(109,33, " 6\diamondsuit ", 'HorizontalAlignment','center','Color',"#CFBAF0",...
    'FontName', 'consolas','FontSize',15)
text(125,33, " 10\diamondsuit ", 'HorizontalAlignment','center','Color',"#A3C4F3",...
    'FontName', 'consolas','FontSize',15)

%% More text

text(115,2, "DONE BY: RAINE HOPKINS", 'HorizontalAlignment','center','Color',"white",...
    'FontName', 'consolas','FontSize',12)
text(115,4, "!LUNAR LANDER!", 'HorizontalAlignment','center','Color',"white",...
    'FontName', 'consolas','FontSize',12)

end

%% Make the hills for Lunar Lander

function hills_creation(xsurf,ysurf)

    for n=1:length(xsurf)-1
        line([xsurf(n), xsurf(n+1)],[ysurf(n),ysurf(n+1)],'Color',[1,1,1],'linewidth',0.5);
        if ysurf(n)==20 && (0 <= xsurf(n)) && (xsurf(n) <= 3.0)
           line([xsurf(n), xsurf(n+1)],[ysurf(n),ysurf(n+1)],'Color','#B9FBC0','linewidth',0.5);
        elseif ysurf(n)==40 && (14.08 <= xsurf(n)) && (xsurf(n) <= 17.8)
            line([xsurf(n), xsurf(n+1)],[ysurf(n),ysurf(n+1)],'Color','#90DBF4','linewidth',0.5);
        elseif ysurf(n)==54 && (23.04 <= xsurf(n)) && (xsurf(n) <= 30.7)
            line([xsurf(n), xsurf(n+1)],[ysurf(n),ysurf(n+1)],'Color','#98F5E1','linewidth',0.5);
        elseif ysurf(n)==30 && (32 <= xsurf(n)) && (xsurf(n) <= 40.8)
            line([xsurf(n), xsurf(n+1)],[ysurf(n),ysurf(n+1)],'Color','#CFBAF0','linewidth',0.5);
        elseif ysurf(n)==50 && (42.24 <= xsurf(n)) && (xsurf(n) <= 48.60)
            line([xsurf(n), xsurf(n+1)],[ysurf(n),ysurf(n+1)],'Color','#BEECF5','linewidth',0.5);
        elseif ysurf(n)==60 && (51.20 <= xsurf(n)) && (xsurf(n) <= 61.40)
            line([xsurf(n), xsurf(n+1)],[ysurf(n),ysurf(n+1)],'Color','#FFCFD2','linewidth',0.5);
        elseif ysurf(n)==40 && (64 <= xsurf(n)) && (xsurf(n) <= 69.10)
            line([xsurf(n), xsurf(n+1)],[ysurf(n),ysurf(n+1)],'Color','#FDE4CF','linewidth',0.5);
        elseif ysurf(n)==10 && (76.8 <= xsurf(n)) && (xsurf(n) <= 85.76)
            line([xsurf(n), xsurf(n+1)],[ysurf(n),ysurf(n+1)],'Color','#F1C0EB','linewidth',0.5);
        elseif ysurf(n)==25 && (90.88 <= xsurf(n)) && (xsurf(n) <= 103.60)
            line([xsurf(n), xsurf(n+1)],[ysurf(n),ysurf(n+1)],'Color','#A3C4F3','linewidth',0.5);
        elseif ysurf(n)==35 && (106.24 <= xsurf(n)) && (xsurf(n) <= 111.30)
            line([xsurf(n), xsurf(n+1)],[ysurf(n),ysurf(n+1)],'Color','#CFBAF0','linewidth',0.5);
        elseif ysurf(n)==20 && (112.64 <= xsurf(n)) && (xsurf(n) <= 117.70)
            line([xsurf(n), xsurf(n+1)],[ysurf(n),ysurf(n+1)],'Color','#FBF8CC','linewidth',0.5);
        elseif ysurf(n)==35 && (120.32 <= xsurf(n)) && (xsurf(n) <= 128)
            line([xsurf(n), xsurf(n+1)],[ysurf(n),ysurf(n+1)],'Color','#A3C4F3','linewidth',0.5);
        end
    end

end

%% Key-press 'listener' function

function KeyDownListener(~, event)


    global Xs Ys Run KeyID theta f
    
    dx = 0.1;

    KeyID = event.Key;
    switch KeyID 
        case "leftarrow" % Turns the ship Anticlockwise
           
           theta = theta - 1;

        case "rightarrow" % Turns the ship clockwise
         
               theta = theta + 1;
        case "uparrow" % Controls the thrust

           if f < 1
               f = f + 0.1;
           else 
               f = 1;
           end

        case "downarrow" % Controls the thrust

           if f > 0
               f = f - 0.1;
           else 
               f = 0;  
           end

        case "escape" % Closes window
            Run = false;
            close all
    end
end

%% CALCULATING ACCELERATION 

function [a_y, a_x, V_x, V_y, Xs, Ys,m_fuel] = physics(m_o, T_max, m_sp, V_x, V_y, Xs, Ys,m_fuel, xMax, xMin, yMax, yMin)
    global KeyID run theta g f GM R h dt 

    % The rate of decrease in Fuel

    m_dot = f * T_max * m_sp;

    % How much fuel is left

    m_fuel = m_fuel - m_dot * dt;

    % The mass of the lander

    m = m_o + m_fuel;

    % Vertical Acceleration

    a_y = ( f * T_max * cosd(theta)) / m - (g - V_x^2 / (R + h));

    % Horizontal Acceleration

    a_x = (f * T_max * sind(theta)) / m;

    % Velocity in the x direction

    V_x = V_x + a_x * dt;

    % Velocity in the y direction

    V_y = V_y + a_y * dt;

    % The x position

    Xs = Xs + V_x * dt;

    % The y position
    
    Ys = Ys + V_y * dt;

%% Boundary
   if Xs >= xMax
       Xs = xMax;
   elseif Xs <= xMin
            Xs = xMin;
   end

   if Ys >= yMax
       Ys = yMax;
   elseif Ys <= yMin
       Ys = yMin;
   end

end

