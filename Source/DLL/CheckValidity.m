function [flgInvalid] = CheckValidity(PoliCondi, PreThickData, PostThickData)

    flgInvalid = 0;
    
    PoliTime = PoliCondi.PoliTime;
    NumPreThickData = PreThickData.NumThickData;
    NumPostThickData = PostThickData.NumThickData;
    
    if PoliTime==0 || NumPreThickData==0 || NumPostThickData==0
        flgInvalid = 1;
    end