function SES = get_SES(Z, P, n)
    RF_Track;
    M = Z>0; % takes only particles with Z>0
    Z = Z(M);
    P = P(M);
    
    num_elements = length(Z);
    start_idx = floor(num_elements * 0.45);  % 45% of the data
    end_idx = ceil(num_elements * 0.55);    % 55% of the data
    [~,indices] = sort(Z);
    Z = Z(indices(start_idx:end_idx));
    P = P(indices(start_idx:end_idx));

    [H, Za] = hist(Z, n); % Makes a histogram
    dz = Za(2) - Za(1);

    Pa = zeros(n, 1);
    for i = 1:n
        Pa(i) = mean(P((Z > Za(i) - dz/2) & (Z < Za(i) + dz/2))); 
    end

    Lin_P = P - interp1(Za, Pa, Z, 'cubic');
    Lin_Z = Z(~isnan(Lin_P)); 
    Lin_P(isnan(Lin_P)) = [];
   
    SES = std(Lin_P) * 1e3; % keV/c, Standard deviation multiplied by 1000
endfunction
