%Generate a table listing the start and end of all the different regions
function [gap_table] = find_gaps(gap_list)  
    %Create a table listing all the starts and ends of contiguous sequences
    %in a binary list
    n_samps = length(gap_list);
    Group = [];
    Quantity = [];
    Start = [];
    End = [];
    %If there are gaps between sampled points, fill in the holes
    for i = 1:n_samps
        if i == 1
            cval = gap_list(i);
            n = 0;
            Start = [Start; i];
        end
        
        nval = gap_list(i);
        
        if nval ~= cval
            Group = [Group; cval];
            Quantity = [Quantity; n];
            End = [End; i-1];
            cval = nval;
            n = 1;
            Start = [Start; i];
        else
            n = n + 1;
        end
        
        if i == n_samps
            if isempty(Group)
                Group = [Group; cval];
                Quantity = [Quantity; n];
                End = [End; i];
            elseif nval == Group(1)
                Quantity(1) = Quantity(1) + n;
                Start(1) = Start(end);
                Start = Start(1:end-1);
            else
                Group = [Group; cval];
                Quantity = [Quantity; n];
                End = [End; i];
            end
        end
    
    end
    
    %Create table for debugging
    gap_table = table(Group,Quantity,Start,End);
end