module SecondMax ();

  int arr[] = {45, 34, 67, 89, 78};
  int max = arr[0];
  int sMax = arr[0];
  initial begin
    foreach (arr[i]) begin
      if (arr[i] > max) begin
        sMax = max;
        max  = arr[i];
      end else if (arr[i] > sMax) begin
        sMax = arr[i];
      end
    end


    $display("SecondMax: %d", sMax);

  end
endmodule
