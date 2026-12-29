% startup.m - run once after opening MATLAB in this folder.
% Adds all project folders (models, parameters, CAD/STEP files) to the path.
root = fileparts(mfilename('fullpath'));
addpath(genpath(root));
fprintf('Furuta pendulum project added to the MATLAB path.\n');
