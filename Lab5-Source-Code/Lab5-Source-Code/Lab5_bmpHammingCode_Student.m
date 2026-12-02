clear variables
clc

%=============== READ THE BMP FILE AND OTHER INPUTS =======================
    % Get the full file path and read the bmp file into rawBits array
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
    % Extract the pixel array into the array sBits
    % Extract the trailer bits into the array trailerBits

%======================== HAMMING CODING ==================================

    % Examine sBits 4 bits at a time. From each 4 bits, generate
    % the corresponding codeword via either a codebook or
    % multiplying the 4 bits with the generator matrix.
    % Write the results into the array tBits (transmitted Bits)

%========= TRANSMISSION OF CODED MESSAGE THROUGH BINARY CHANNEL ===========
    
    % Flip each element in tBits with probability f
    % and get a (corrupted) array rBits (received Bits)
    
%============== PERFORM DECODING ON THE CORRUPTED MESSAGE =================

    % Examine rBits 7 bits i.e., one codeword at a time and
    % calculate the syndrome z by multiplying those 7 bits with
    % the parity check matrix H (be reminded of the dimension of H).
    % From the obtained z, check the table and see which bit needs
    % to be reversed. Reverse that bit to obtain a legit codeword and
    % trace back the original 4 bits from that codeword.
    % Write the result into an array shBits
    % which corresponds to the decoded message

%============= COMPARE THE ORIGINAL WITH THE DECODED MESSAGE ==============
    
    % Compare the two array sBits and shBits (which should be of same size)
    % and count the number of bit differences between the two
    % Calculate the bit error rate 
    % i.e., number of errorneous bit / number of uncoded bits
    
%========== OUTPUT THE DECODED IMAGE INTO A READABLE BMP FILE =============
    
    % Re-append the headerBits and trailerBits to the decoded message shBits
    % to get an array shRawBits corresponding to a standard, readable BMP file
    
    % Write the output to the same directory as the original image
        [filepath,name,ext] = fileparts([path,file]);
        fid = fopen([filepath, '\' , name, '_Hamming74_f=', num2str(f,2), ext],'w');
        fwrite(fid,shRawBits,'ubit1');
        fclose('all');
