class Account;
  int    acc_no;
  string holder_name;
  real   balance;

  static string tx_history[$];

  function new(int acc_no, string holder_name, real balance);
    this.acc_no      = acc_no;
    this.holder_name = holder_name;
    this.balance     = balance;
  endfunction

  function void deposit(real amount);
    this.balance += amount;
    tx_history.push_back($sformatf("ACC %0d: DEPOSIT  +%0.2f", acc_no, amount));
    $display("[DEPOSIT]  Acc %0d (%s): +%0.2f | New Balance = %0.2f",
             acc_no, holder_name, amount, balance);
  endfunction

  function void withdraw(real amount);
    if (amount > this.balance) begin
      tx_history.push_back($sformatf("ACC %0d: WITHDRAW %0.2f [FAILED - LOW BALANCE]",
                                     acc_no, amount));
      $display("[ERROR]    Acc %0d (%s): Cannot withdraw %0.2f (Balance = %0.2f is too low!)",
               acc_no, holder_name, amount, balance);
    end else begin
      this.balance -= amount;
      tx_history.push_back($sformatf("ACC %0d: WITHDRAW -%0.2f", acc_no, amount));
      $display("[WITHDRAW] Acc %0d (%s): -%0.2f | New Balance = %0.2f",
               acc_no, holder_name, amount, balance);
    end
  endfunction

  virtual function void display();
    $display("Acc #%0d | Holder: %-12s | Balance: %8.2f",
             acc_no, holder_name, balance);
  endfunction
endclass

class SavingsAccount extends Account;
  real interest_rate;

  function new(int acc_no, string holder_name, real balance, real interest_rate);
    super.new(acc_no, holder_name, balance);
    this.interest_rate = interest_rate;
  endfunction

  function void add_interest();
    real interest = this.balance * (this.interest_rate / 100.0);
    this.balance += interest;
    tx_history.push_back($sformatf("ACC %0d: INTEREST +%0.2f", acc_no, interest));
    $display("[INTEREST] Acc %0d (%s): +%0.2f (%0.1f%%) | New Balance = %0.2f",
             acc_no, holder_name, interest, interest_rate, balance);
  endfunction

  virtual function void display();
    super.display();
    $display("         |-> Type: Savings (Rate: %0.1f%%)", interest_rate);
  endfunction
endclass

program bank_tb;
  Account        bank[int];
  SavingsAccount s1, s2;

  initial begin
    bank[101] = new(101, "Aarav", 1000.00);
    s1        = new(102, "Diya",  2000.00, 5.0);
    s2        = new(103, "Rohan",  500.00, 4.0);
    bank[102] = s1;
    bank[103] = s2;

    $display("--- Opening Accounts (Stored in Associative Array bank[int]) ---");
    foreach (bank[id]) bank[id].display();

    $display("\n--- Executing Transactions ---");
    bank[101].deposit(500.00);
    bank[101].withdraw(300.00);
    bank[102].deposit(1000.00);
    s1.add_interest();
    bank[103].withdraw(800.00);

    $display("\n--- Final Account Balances ---");
    foreach (bank[id]) bank[id].display();

    $display("\n--- Transaction History Queue (%0d entries) ---", Account::tx_history.size());
    foreach (Account::tx_history[i])
      $display("  tx[%0d]: %s", i, Account::tx_history[i]);
  end
endprogram
