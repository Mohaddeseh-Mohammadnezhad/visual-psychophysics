Screen('Preference','SkipSyncTests',0)
numscreen = Screen('Screens');
[wPtr,rect] = Screen('OpenWindow', max(numscreen), [255 255 255]);

%% Draw an image in the center of screen
bird = imread('bird.jpg');
BirdTexture = Screen('MakeTexture',wPtr,bird);
[BirdHeight,BirdWidth,Birdcolor] = size(bird); %size
Bird_location = [rect(3)/2 - BirdWidth/2, rect(4)/2 - BirdHeight/2, rect(3)/2 + BirdWidth/2, rect(4)/2 + BirdHeight/2]; %centering
Screen('DrawTexture',wPtr,BirdTexture,[],Bird_location)
Screen('Flip',wPtr);

%% press a key
WaitSecs(0.5)
KbReleaseWait;
KbWait();
%% Clear the screen
Screen('FillRect', wPtr,[255,255,255]);
Screen('Flip',wPtr);
WaitSecs(3)

%% press a key again
KbReleaseWait;
KbWait();

%% First image with distractor / loop

% Load images
bird = imread('bird.jpg'); 
burger = imread('burger.jpg'); 

% Create PTB textures
BirdTexture = Screen('MakeTexture', wPtr, bird);
BurgerTexture = Screen('MakeTexture', wPtr, burger);

% Define initial positions for the distractor
[BurgerHeight,BurgerWidth,Burgercolor] = size(burger);
% Keep the two pictures in different halves of the screen
halfWidth = floor(rect(3)/2);
if halfWidth < max(BirdWidth,BurgerWidth) || rect(4) < max(BirdHeight,BurgerHeight)
    Screen('CloseAll');
    error('Screen is too small for these images.');
end
%Loop
for i = 1:5
    % Randomize positions without overlapping the pictures
    if randi(2) == 1
        xBird(i) = randi([0, halfWidth-BirdWidth]);
        xBurger(i) = randi([halfWidth, rect(3)-BurgerWidth]);
    else
        xBird(i) = randi([halfWidth, rect(3)-BirdWidth]);
        xBurger(i) = randi([0, halfWidth-BurgerWidth]);
    end
    yBird(i) = randi([0, rect(4)-BirdHeight]);
    yBurger(i) = randi([0, rect(4)-BurgerHeight]);

    % Destination rectangles for drawing images
    destRectBird = [xBird(i), yBird(i), xBird(i) + BirdWidth, yBird(i) + BirdHeight];
    destRectBurger = [xBurger(i), yBurger(i), xBurger(i) + BurgerWidth, yBurger(i) + BurgerHeight];
    
    % Draw the images in new positions
    Screen('DrawTexture', wPtr, BirdTexture, [], destRectBird);
    Screen('DrawTexture', wPtr, BurgerTexture, [], destRectBurger);
    % Flip to the screen
    Screen('Flip', wPtr);
    WaitSecs(0.5)
    KbReleaseWait;
    KbWait()
end

Screen('CloseAll');
