package packet_pkg;

  class Header;
    bit [7:0] src, dst;
    int       ptype;

    function new(bit [7:0] src = 0, bit [7:0] dst = 0, int ptype = 0);
      this.src   = src;
      this.dst   = dst;
      this.ptype = ptype;
    endfunction

    function Header copy();
      Header h = new(this.src, this.dst, this.ptype);
      return h;
    endfunction
  endclass

  class Packet;
    bit [7:0] addr;
    bit [7:0] data;
    Header    hdr;

    function new(bit [7:0] addr = 0, bit [7:0] data = 0,
                 bit [7:0] src = 0, bit [7:0] dst = 0, int ptype = 0);
      this.addr = addr;
      this.data = data;
      this.hdr  = new(src, dst, ptype);
    endfunction

    virtual function void print();
      $display("[Packet] addr=0x%02h data=0x%02h | hdr(src=0x%02h, dst=0x%02h, type=%0d)",
               addr, data, hdr.src, hdr.dst, hdr.ptype);
    endfunction

    virtual function Packet copy();
      Packet p = new(this.addr, this.data, this.hdr.src, this.hdr.dst, this.hdr.ptype);
      return p;
    endfunction
  endclass

  class ErrorPacket extends Packet;
    bit err_flag;

    function new(bit [7:0] addr = 0, bit [7:0] data = 0,
                 bit [7:0] src = 0, bit [7:0] dst = 0, int ptype = 0,
                 bit err_flag = 1'b1);
      super.new(addr, data, src, dst, ptype);
      this.err_flag = err_flag;
    endfunction

    virtual function void print();
      super.print();
      $display("         -> [ErrorPacket] err_flag=%0b", err_flag);
    endfunction

    virtual function Packet copy();
      ErrorPacket ep = new(this.addr, this.data, this.hdr.src, this.hdr.dst,
                           this.hdr.ptype, this.err_flag);
      return ep;
    endfunction
  endclass

  class BigPacket extends Packet;
    byte payload[];

    function new(bit [7:0] addr = 0, bit [7:0] data = 0,
                 bit [7:0] src = 0, bit [7:0] dst = 0, int ptype = 0,
                 int size = 0);
      super.new(addr, data, src, dst, ptype);
      this.payload = new[size];
    endfunction

    virtual function void print();
      super.print();
      $display("         -> [BigPacket] payload(%0d)=%p", payload.size(), payload);
    endfunction

    virtual function Packet copy();
      BigPacket bp = new(this.addr, this.data, this.hdr.src, this.hdr.dst,
                         this.hdr.ptype, this.payload.size());
      foreach (this.payload[i])
        bp.payload[i] = this.payload[i];
      return bp;
    endfunction
  endclass

endpackage
