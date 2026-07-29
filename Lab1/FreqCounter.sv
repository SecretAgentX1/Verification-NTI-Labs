module FreqCounter ();

  int arr[] = {8, 3, 3, 4, 5, 6, 3, 5, 4, 6, 8, 7, 6, 4, 3, 5, 6};
  int freqArray[int] = '{default: 0};
  initial begin
    foreach (arr[i]) begin
      freqArray[arr[i]]++;
    end


    $display("%p", freqArray);
  end


endmodule
