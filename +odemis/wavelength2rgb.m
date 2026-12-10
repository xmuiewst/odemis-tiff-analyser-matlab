function rgb = wavelength2rgb(wavelength)
wavelength = min(max(double(wavelength), 380), 780);

if wavelength <= 440
    r = (440 - wavelength) / (440 - 380);
    g = 0.0;
    b = 1.0;
elseif wavelength <= 490
    r = 0.0;
    g = (wavelength - 440) / (490 - 440);
    b = 1.0;
elseif wavelength <= 510
    r = 0.0;
    g = 1.0;
    b = (510 - wavelength) / (510 - 490);
elseif wavelength <= 580
    r = (wavelength - 510) / (580 - 510);
    g = 1.0;
    b = 0.0;
elseif wavelength <= 645
    r = 1.0;
    g = (645 - wavelength) / (645 - 580);
    b = 0.0;
else
    r = 1.0;
    g = 0.0;
    b = 0.0;
end

if wavelength <= 420
    factor = 0.3 + 0.7 * (wavelength - 380) / (420 - 380);
elseif wavelength <= 700
    factor = 1.0;
else
    factor = 0.3 + 0.7 * (780 - wavelength) / (780 - 700);
end

rgb = [r, g, b] * factor;
rgb = max(0, min(1, rgb));
end
