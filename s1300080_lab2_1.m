clear variables
clc

%=============== READ THE BMP FILE AND OTHER INPUTS =======================


[file,path] = uigetfile('*.bmp');
fid = fopen([path,file]);
rawBits = fread(fid,'*ubit1')';
fclose('all');



    % Get other necessary parameters
        f = input('Input the flipping probability of binary symmetric channel (0 <= f <= 1): ');
        bitsPerByte = 8;

%================== EXTRACT THE PIXEL ARRAY FROM THE ARRAY ================
    % Write a function b2d to convert a bit array into a decimal number,


    % assuming that the leftmost bit is the least significant bit

    % Find the starting point and ending point of pixel array
        dataOffset = b2d(rawBits(10*bitsPerByte+1:14*bitsPerByte));       % Offset (in BYTES) from the file's start to the pixel array *
        imWidth = b2d(rawBits(18*bitsPerByte+1:22*bitsPerByte));          % Width of the image in pixels 
        imHeight = b2d(rawBits(22*bitsPerByte+1:26*bitsPerByte));         % Height of the image in pixels
        bitDepth = b2d(rawBits(28*bitsPerByte+1:30*bitsPerByte));         % Number of bits per pixel
        imSize = imHeight*ceil(imWidth*bitDepth/32)*32;                   % Size of the pixel array (in BITS) *
    
    % Extract the header bits into the array headerBits
        bitm = dataOffset * 8 + 1;
        header = rawBits(1:bitm - 1);
    % Extract the pixel array into the array sBits
        bitn = bitm + imSize - 1;


    % Extract the trailer bits into the array trailerBits
        trailer = rawBits(bitn + 1: end);

%========= TRANSMISSION OF UNCODED MESSAGE THROUGH BINARY CHANNEL ===========
    
    % Flip each element in sBits with probability f
    % and get a (corrupted) array rBits (received Bits)
        
    %(task1) sBits = rawBits(bitm:bitn);
    
    %Task2 sbits begin head and end include trailer
        sBits = rawBits(1:end);
        rBits = sBits;
        randArray = rand(size(sBits));
        rBits(randArray <= f) = ~rBits(randArray <= f);

%============= COMPARE THE ORIGINAL WITH THE DECODED MESSAGE ==============
    
    % Compare the two array sBits and rBits (which should be of same size)
    % and count the number of bit differences between the two
    % Calculate the bit error rate 
    % i.e., number of errorneous bit / number of uncoded bits
    numErrors = sum(sBits ~= rBits);
    bitErrorRate = numErrors / length(sBits);
    disp(['Bit Error Rate: ',num2str(bitErrorRate)]);
    disp(['number of errorneous bit: ',num2str(numErrors)]);
%========== OUTPUT THE DECODED IMAGE INTO A READABLE BMP FILE =============
    
    % Re-append the headerBits and trailerBits to the decoded message rBits
    % to get an array rRawBits corresponding to a standard, readable BMP file
    shRawBits = [header,rBits,trailer];
    % Write the output to the same directory as the original image
        [filepath,name,ext] = fileparts([path,file]);
        fid = fopen([filepath, '\' , name, '_NoCoding_f=', num2str(f,2), ext],'w');
        fwrite(fid,shRawBits,'ubit1');
        fclose('all');

        
        function decVal = b2d(binArray)
    decVal = 0;
    for idx = 1 : length(binArray)
        if binArray(idx) == 1
            decVal = decVal + 2^(idx-1);
        end
    end
        end

      

