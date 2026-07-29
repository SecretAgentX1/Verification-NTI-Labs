module MaxCons ();
  int arr[] = {1, 1, 0, 1, 1, 1, 1, 0, 0, 0, 1};
  int tempMax = arr[0];
  int maxCounter = 0;
  int tmp = arr[0];
  int counter = 1;
  initial begin
    for (int i = 1; i < arr.size(); i++) begin
      if (arr[i] == arr[i-1]) begin
        counter++;
      end else begin
        tmp = arr[i];
        counter = 1;
      end
      if (counter > maxCounter) begin
        maxCounter = counter;
        tempMax = tmp;
      end

    end

    $display("Value is: %d", tempMax);
    $display("Number is: %d", maxCounter);
  end
endmodule
