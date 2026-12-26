function setup_iac_simulation()
%SETUP_IAC_SIMULATION  Add paths. Toolbox optional; Kepler/ECEF always available.

    root = fileparts(mfilename('fullpath'));
    addpath(root);

    fprintf('IAC LEO D2D Simulation — setup\n');
    fprintf('Root: %s\n\n', root);

    hasComm = exist('berawgn', 'file') == 2;
    hasSat  = exist('satelliteScenario', 'file') == 2;

    fprintf('Communications Toolbox           : %s\n', yesno(hasComm));
    fprintf('Satellite Communications Toolbox : %s\n', yesno(hasSat));
    if ~hasSat
        fprintf('Kepler/ECEF fallback             : YES (paper-consistent)\n');
    end
    fprintf('\n');

    outDir = fullfile(root, 'results');
    if ~exist(outDir, 'dir')
        mkdir(outDir);
    end
end

function s = yesno(flag)
    if flag, s = 'YES'; else, s = 'NO'; end
end
