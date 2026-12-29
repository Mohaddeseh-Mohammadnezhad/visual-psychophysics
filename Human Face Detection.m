clear all
clc

% Set up screen parameters
screenDistance = 30;    % Distance from participant to screen (in inches)
screenHeight = 15;      % Height of the screen (in inches)
screenGamma = 2;        % Gamma value from monitor calibration
maxLuminance = 100;     % Example value (not measured in this script)
backgroundGray = 0.5;   % Background color (0 = black, 1 = white, 0.5 = gray)

Screen('Preference', 'SkipSyncTests', 0); 
[window, screenRect] = Screen('OpenWindow', max(Screen('Screens')), [128 128 128]);  % 128/255 = 0.5 gray

%  Load images 
imageFolder = fullfile(pwd, 'images');  % Path to the folder containing images
imageFiles = dir(fullfile(imageFolder, '*.jpg'));
numImages = length(imageFiles);

% Define noise levels to add to images (20%, 50%, 80% as per slide)
noiseLevels = [0.2, 0.5, 0.8];  
numNoiseLevels = length(noiseLevels);

% Create textures 
textures = cell(numImages, numNoiseLevels);  
for i = 1:numImages
    originalImage = imread(fullfile(imageFolder, imageFiles(i).name));  
    resizedImage = imresize(originalImage, [300 300]);  
    for j = 1:numNoiseLevels
        noisyImage = imnoise(resizedImage, 'salt & pepper', noiseLevels(j));  
        textures{i, j} = Screen('MakeTexture', window, noisyImage); 
    end
end

%fixation cross 
[x, y] = meshgrid(-128:127, 128:-1:-127);  % Create a 256x256 grid
crossMatrix = 127 * (1 - ((y == 0 & x > -15 & x < 15) | (x == 0 & y > -15 & y < 15))) + 1;
fixationTexture = Screen('MakeTexture', window, uint8(crossMatrix));  % Convert to texture
fixationRect = CenterRect([0 0 screenRect(3)/3 screenRect(3)/3], screenRect);  % Center a smaller rectangle

stimSize = 100;  % Width and height of the stimulus in pixels
stimRect = CenterRect([0 0 stimSize stimSize], screenRect);  % Center it on the screen

%  timings 
fixationTime = 0.5;  % for fixation cross
stimulusTime = 0.3;  % for image presentation
delayTime = 0.5;     % delay before response

% Prepare trial structure 
numTrials = 36;  
% Data: trial number, image index, detection, correct, response time, noise, face present
responseData = nan(numTrials, 7);
responseData(:, 1) = (1:numTrials)'; 

% Identify human and animal pictures by their file names
humanImages = [];
animalImages = [];
for i = 1:numImages
    if strncmp(imageFiles(i).name, 'human_', 6)
        humanImages = [humanImages i];
    elseif strncmp(imageFiles(i).name, 'animal_', 7)
        animalImages = [animalImages i];
    end
end

% Six human and six animal trials at each noise level
trialSequence = [];
for j = 1:numNoiseLevels
    for i = 1:6
        humanIndex = humanImages(mod(i-1,length(humanImages))+1);
        animalIndex = animalImages(mod(i+j-2,length(animalImages))+1);
        trialSequence = [trialSequence; humanIndex j 1; animalIndex j 0];
    end
end
trialSequence = trialSequence(randperm(numTrials), :);

% Show instructions 
Screen('TextFont', window, 'Times');  
Screen('TextSize', window, 15);       
instructions = ['In each picture, press F if you see a human face, or N if not. ' ...
                'Press ESC at a response prompt to quit. Press any key to begin.'];
DrawFormattedText(window, instructions, 'center', 'center', [255 255 255]); 
Screen('Flip', window);  
KbReleaseWait;
KbWait(); 
Screen('Flip', window);  

for trial = 1:numTrials
  
    imageNum = trialSequence(trial, 1);
    noiseNum = trialSequence(trial, 2);
    facePresent = trialSequence(trial, 3);
    currentTexture = textures{imageNum, noiseNum};  % Select the texture

    % 1. Show fixation cross
    Screen('DrawTexture', window, fixationTexture, [], fixationRect);
    Screen('Flip', window);
    WaitSecs(fixationTime);

    % 2. Show the stimulus (noisy image)
    Screen('DrawTexture', window, currentTexture, [], stimRect);
    Screen('Flip', window);
    WaitSecs(stimulusTime);

    % 3. Show fixation cross again during delay
    Screen('DrawTexture', window, fixationTexture, [], fixationRect);
    Screen('Flip', window);
    WaitSecs(delayTime);

    % 4. Collect response
    KbReleaseWait;
    DrawFormattedText(window, 'Press F for human face, N otherwise', 'center', 'center', [255 255 255]);
    responseStart = Screen('Flip', window);
    KbName('UnifyKeyNames');

    % Wait for F or N
    keyPressed = false;
    while ~keyPressed
        [~, timePressed, keyCode] = KbCheck;
        if keyCode(KbName('ESCAPE'))
            sca;
            save('face_detection_results.mat', 'responseData', 'trialSequence');
            return;
        elseif keyCode(KbName('f')) && ~keyCode(KbName('n'))
            detected = 1;
            keyPressed = true;
        elseif keyCode(KbName('n')) && ~keyCode(KbName('f'))
            detected = 0;
            keyPressed = true;
        end
        WaitSecs(0.001);
    end
    responseTime = timePressed - responseStart;

    responseData(trial, 2) = imageNum;         
    responseData(trial, 3) = detected;       
    responseData(trial, 4) = (detected == facePresent); 
    responseData(trial, 5) = responseTime;
    responseData(trial, 6) = noiseLevels(noiseNum);
    responseData(trial, 7) = facePresent;      
end
sca;
save('face_detection_results.mat', 'responseData', 'trialSequence');
