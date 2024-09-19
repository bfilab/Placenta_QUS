function [new_list] = auto_fill(old_list)
    n_samps = length(old_list);

    gap_table = find_gaps(old_list);
    
    Group = gap_table.Group;
    Quantity = gap_table.Quantity;
    Start = gap_table.Start;
    End = gap_table.End;
    
    %If there are more than 2 groups, fill in the gaps of the smallest 0
    %value groups
    
    if length(Group) > 2
        for i = 1:length(Group)
            if i == 1
                max_gap = [];
            end
    
            if Group(i) == 0
                if isempty(max_gap) || Quantity(i) > Quantity(max_gap)
                    max_gap = i;
                end
            end
        end
        %Create new curve with the smallest gaps filled in
        new_list = ones(n_samps,1);
        gap_start = Start(max_gap);
        gap_end = End(max_gap);
        if gap_start < gap_end
            new_list(Start(max_gap):End(max_gap)) = 0;
        else
            new_list(gap_start:end) = 0;
            new_list(1:gap_end) = 0;
        end
    else
        new_list = old_list;
    end

end