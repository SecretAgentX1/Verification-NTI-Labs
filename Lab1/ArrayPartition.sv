module ArrayPartition ();
  int arr[] = {9, 7, 4, 6, 2, 8, 6, 5};


  int even[$];
  int odd[$];
  bit flag = 0;
  initial begin
    foreach (arr[i]) begin
      if (arr[i] % 2 == 0) begin
        even.push_back(arr[i]);
      end else begin
        odd.push_back(arr[i]);
      end
    end
    flag = 1;
    $display("EVEN %p ,  ODD %p", even, odd);
  end



endmodule
