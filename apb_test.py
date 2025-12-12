import cocotb
import random, os
from cocotb.triggers import RisingEdge, Timer
from cocotb.clock import Clock
import pyuvm
from pyuvm import *
import numpy as np

#os.environ['COCOTB_RESOLVE_X'] = 'zeros'

class TestBfm(metaclass=utility_classes.Singleton):
    def __init__(self):
        self.samples = int(np.pow(2,int(os.environ.get('AWIDTH'))))
        
    async def reset_gen(self,num_clk):
        cocotb.top.prst.value = 1
        cocotb.top.psel.value = 0
        cocotb.top.penable.value = 0    
        cocotb.top.pwrite.value = 0
        cocotb.top.paddr.value = 0
        cocotb.top.pwdata.value = 0
        for _ in range(num_clk):
            await RisingEdge(cocotb.top.pclk)  # wait for falling edge/"negedge"
        cocotb.top.prst.value = 0
    
    async def apb_bfm(self, r_wb, addr, wdata):
        #await RisingEdge(cocotb.top.pclk)
        cocotb.top.psel.value = 1
        cocotb.top.paddr.value = addr
        if (r_wb):
            cocotb.top.pwrite.value = 0
            cocotb.top.pwdata.value = 0
        else:
            cocotb.top.pwrite.value = 1
            cocotb.top.pwdata.value = wdata
        
        await RisingEdge(cocotb.top.pclk)
        cocotb.top.penable.value = 1
        await RisingEdge(cocotb.top.pclk)
        while ( not cocotb.top.pready.value):
            await RisingEdge(cocotb.top.pclk)
        temp = cocotb.top.prdata.value
        self.rdata = temp.to_unsigned()
        
        cocotb.top.psel.value = 0
        cocotb.top.penable.value = 0

class TestSeqItem(uvm_sequence_item):
    def __init__(self, name):
        super().__init__(name)
        self.maxi = int(np.pow(2,int(os.environ.get('DWIDTH'))))-1
        self.data = random.randint(0,self.maxi)

class TestSeq(uvm_sequence):
    def __init__(self, name):
        super().__init__(name)
        
    async def body(self):
        bfm = TestBfm()
        for i in range(bfm.samples):
            item = TestSeqItem("item")
            await self.start_item(item)
            await self.finish_item(item)

class MonSeq(uvm_sequence):
    async def body(self):
        monitor = ConfigDB().get(None, "", "MON")
        bfm = TestBfm()
        data = 0
        for addr in range(bfm.samples):
            await bfm.apb_bfm(1,addr,0)
            monitor.ap.write(bfm.rdata)
            addr = addr + 1
            
class TestAllSeq(uvm_sequence):
    async def body(self):
        seqr = ConfigDB().get(None, "", "SEQR")
        self.test = TestSeq("test")
        await self.test.start(seqr)

class MonAllSeq(uvm_sequence):
    async def body(self):
        seqr = ConfigDB().get(None, "", "SEQR")
        self.mon = MonSeq("mon")
        await self.mon.start(seqr)
                
class TestDriver(uvm_driver):
    def build_phase(self):
        self.ap = uvm_analysis_port("ap", self)
        self.bfm = TestBfm()
        
    async def run_phase(self):
        await self.bfm.reset_gen(5)
        addr = 0;
        while True:
            item = await self.seq_item_port.get_next_item()
            data = item.data
            self.ap.write(data)
            await self.bfm.apb_bfm(0,addr,data)
            addr = addr + 1
            self.seq_item_port.item_done()
            
class TestMonitor(uvm_component):
    def build_phase(self):
        self.ap = uvm_analysis_port("ap", self)

class TestScoreBoard(uvm_component):
    def build_phase(self):
        self.stim_fifo = uvm_tlm_analysis_fifo("stim_fifo", self)
        self.stim_get_port = uvm_get_port("stim_get_port", self)
        self.stim_export = self.stim_fifo.analysis_export
        self.receive_fifo = uvm_tlm_analysis_fifo("receive_fifo", self)
        self.receive_get_port = uvm_get_port("receive_get_port", self)
        self.receive_export = self.receive_fifo.analysis_export
        
    def connect_phase(self):
        self.stim_get_port.connect(self.stim_fifo.get_export)
        self.receive_get_port.connect(self.receive_fifo.get_export)
        
    def do_compare(self):
        while (self.stim_get_port.can_get() or self.receive_get_port.can_get()):
            sdata = self.stim_get_port.try_get()
            rdata = self.receive_get_port.try_get()
            assert (sdata[1] == rdata[1]), "stim data NOT equal receive data"      
 
    def check_phase(self):
        self.do_compare()
        
        
class TestEnv(uvm_env):
    def build_phase(self):
        self.clk_drv = Clock(cocotb.top.pclk, 5, "ns")
        self.clk_drv.start()
        self.driver = TestDriver.create("driver", self)
        self.seqr = uvm_sequencer("seqr", self)
        self.scoreboard = TestScoreBoard("scoreboard", self)
        self.monitor = TestMonitor("monitor", self)
        ConfigDB().set(None, "*", "SEQR", self.seqr)
        ConfigDB().set(None, "*", "DRV", self.driver)
        ConfigDB().set(None, "*", "MON", self.monitor)

    def connect_phase(self):
        self.driver.ap.connect(self.scoreboard.stim_export)
        self.driver.seq_item_port.connect(self.seqr.seq_item_export)
        self.monitor.ap.connect(self.scoreboard.receive_export)
             
@pyuvm.test()
class apb_test(uvm_test):
    """APB Test"""
    
    def build_phase(self):
        self.env = TestEnv("env", self)

    def end_of_elaboration_phase(self):
        self.test_all = TestAllSeq.create("test_all")
        self.mon_all = MonAllSeq.create("mon_all")
        
    async def run_phase(self):
        self.raise_objection()
        await self.test_all.start()
        await self.mon_all.start()
        self.drop_objection()
