program packet_tb;
  import packet_pkg::*;

  Packet      p1, p_shallow, p_deep;
  ErrorPacket e1, ep_cast, ep_fail;
  BigPacket   b1;
  Packet      pkt_q[$];

  initial begin
    p1 = new(8'h10, 8'hAB, 8'h01, 8'h02, 1);
    e1 = new(8'h20, 8'hCD, 8'h03, 8'h04, 2, 1'b1);
    b1 = new(8'h30, 8'hEF, 8'h05, 8'h06, 3, 4);
    b1.payload = '{8'h11, 8'h22, 8'h33, 8'h44};

    pkt_q.push_back(p1);
    pkt_q.push_back(e1);
    pkt_q.push_back(b1);

    $display("--- 1. Polymorphic print() on Queue of Packet Handles ---");
    foreach (pkt_q[i]) begin
      $display("pkt_q[%0d]:", i);
      pkt_q[i].print();
    end

    $display("\n--- 2. $cast Downcast Verification ---");
    if ($cast(ep_cast, pkt_q[1]))
      $display("$cast(ep_cast, pkt_q[1]) SUCCEEDED -> err_flag=%0b", ep_cast.err_flag);
    if (!$cast(ep_fail, pkt_q[0]))
      $display("$cast(ep_fail, pkt_q[0]) FAILED (base handle is not an ErrorPacket)");

    $display("\n--- 3. Shallow Copy (new p1) vs Deep Copy (p1.copy()) ---");
    p_shallow = new p1;
    p_deep    = p1.copy();

    $display("BEFORE modify: p1.hdr.src=0x%02h, p_shallow.hdr.src=0x%02h, p_deep.hdr.src=0x%02h",
             p1.hdr.src, p_shallow.hdr.src, p_deep.hdr.src);

    p_shallow.hdr.src = 8'hAA;
    $display("AFTER p_shallow.hdr.src = 0xAA:");
    $display("  p1.hdr.src        = 0x%02h  <-- CHANGED! (shared Header handle)", p1.hdr.src);
    $display("  p_shallow.hdr.src = 0x%02h", p_shallow.hdr.src);
    $display("  p_deep.hdr.src    = 0x%02h  <-- UNCHANGED! (independent Header)", p_deep.hdr.src);

    p_deep.hdr.src = 8'hFF;
    $display("AFTER p_deep.hdr.src = 0xFF:");
    $display("  p1.hdr.src        = 0x%02h  <-- STILL 0xAA (unaffected by deep copy)", p1.hdr.src);
    $display("  p_deep.hdr.src    = 0x%02h", p_deep.hdr.src);
  end
endprogram
