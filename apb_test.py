import cocotb
import random, os
from cocotb.triggers import RisingEdge, FallingEdge, Timer
from cocotb.clock import Clock
import pyuvm
from pyuvm import *
import numpy as np
import matplotlib.pyplot as plt

os.environ['COCOTB_RESOLVE_X'] = 'zeros'

class TestBfm(metaclass=utility_classes.Singleton):
    def __init__(self, name):
        #self.samples = int(np.pow(2,int(os.environ.get('AWIDTH'))))
        self.Fs = int(np.pow(2,int(os.environ.get('AWIDTH'))))
        self.T = 1/self.Fs
        self.t = np.arange(0,1,self.T)
        self.t4 = np.arange(0,self.Fs,1)
        self.scalef = 0

    def sine_plot(self, x, y):
        timeout = 5
        plt.plot(x, y)
        # Adding labels and title
        plt.xlabel('X-axis')
        plt.ylabel('Y-axis')
        plt.title('Time Base Plot')
        # Display the graph
        # Get the current figure manager
        manager = plt.get_current_fig_manager()
        # Create a timer that will close the figure after `timeout` seconds
        timer = manager.canvas.new_timer(interval=timeout * 1000)  # milliseconds
        timer.add_callback(plt.close)
        timer.start()
        plt.show()
        
        y_f = np.fft.fft(y)
        x_f = np.linspace(0.0, 1.0 / (2.0 * self.T), self.Fs // 2)
        plt.plot(x_f, 2.0 / self.Fs * np.abs(y_f[: self.Fs // 2]))
        plt.title('FFT Plot')
        # Get the current figure manager
        manager = plt.get_current_fig_manager()
        # Create a timer that will close the figure after `timeout` seconds
        timer = manager.canvas.new_timer(interval=timeout * 1000)  # milliseconds
        timer.add_callback(plt.close)
        timer.start()
        plt.show()
        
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
            await FallingEdge(cocotb.top.pclk)
        await FallingEdge(cocotb.top.pclk)
        temp = cocotb.top.prdata.value
        self.rdata = temp.to_signed()
        
        cocotb.top.psel.value = 0
        cocotb.top.penable.value = 0

class TestSeqItem(uvm_sequence_item):
    data = 0
    
    def get_data(self, x):
        maxi = int(np.pow(2,int(os.environ.get('DWIDTH'))-1))-1
        data = random.randint(-maxi,maxi)
        return data

class PlotSeqItem(uvm_sequence_item):    
    data = 0
    
    def get_data(self, i):
        bfm = ConfigDB().get(None, "", "BFM")
        x = bfm.t[i]
        freq1 = int(os.environ.get('F1'))
        freq2 = int(os.environ.get('F2'))
        freq3 = int(os.environ.get('F3'))
        scalef = int(np.pow(2,int(os.environ.get('DWIDTH'))-3))-1
        bfm.scalef = scalef
        data = int(scalef * (np.sin(2.0*x*np.pi*freq1) + np.sin(2.0*x*np.pi*freq2) + \
                    np.sin(2.0*x*np.pi*freq3)))
        return data

class PlotSeqItem2(uvm_sequence_item):    
    data = 0
    
    def get_data(self, i):
        bfm = ConfigDB().get(None, "", "BFM")
        x = (bfm.t4[i]-(bfm.Fs/2))*4
        freq1 = int(os.environ.get('F1'))
        scalef = int(np.pow(2,int(os.environ.get('DWIDTH'))-1))-1
        bfm.scalef = scalef
        if x == 0:
            tdata = 1.0
        else:
            tdata = np.sin(2.0*x*np.pi*bfm.T)/(2.0*x*np.pi*bfm.T)
        data = int(scalef * tdata)
        return data
        
class TestSeq(uvm_sequence):       
    async def body(self):
        bfm = ConfigDB().get(None, "", "BFM")
        for i in range(bfm.Fs):
            item = TestSeqItem.create("item")
            item.data = item.get_data(i)
            await self.start_item(item)
            await self.finish_item(item)

class MonSeq(uvm_sequence):
    async def body(self):
        monitor = ConfigDB().get(None, "", "MON")
        bfm = ConfigDB().get(None, "", "BFM")
        data = 0
        for addr in range(bfm.Fs):
            await bfm.apb_bfm(1,addr,0)
            monitor.ap.write(bfm.rdata)
            addr = addr + 1
            
class TestAllSeq(uvm_sequence):
    async def body(self):
        seqr = ConfigDB().get(None, "", "SEQR")
        test = TestSeq("test")
        await test.start(seqr)

class MonAllSeq(uvm_sequence):
    async def body(self):
        seqr = ConfigDB().get(None, "", "SEQR")
        mon = MonSeq("mon")
        await mon.start(seqr)
                
class TestDriver(uvm_driver):
    def build_phase(self):
        self.ap = uvm_analysis_port("ap", self)
        
    async def run_phase(self):
        bfm = ConfigDB().get(None, "", "BFM")
        await bfm.reset_gen(5)
        addr = 0;
        while True:
            item = await self.seq_item_port.get_next_item()
            data = item.data
            self.ap.write(data)
            await bfm.apb_bfm(0,addr,data)
            addr = addr + 1
            self.seq_item_port.item_done()
        
class TestMonitor(uvm_component):
    def build_phase(self):
        self.ap = uvm_analysis_port("ap", self)

class TestCompare(uvm_component):
    def do_check(self, sport, rport):
        cocotb.log.info("TestCompare")
        while (sport.can_get() or rport.can_get()):
            sdata = sport.try_get()
            rdata = rport.try_get()
            #cocotb.log.info("sdata = %d; rdara = %d", sdata[1], rdata[1])
            assert (sdata[1] == rdata[1]), "stim data NOT equal receive data"      

class TestPlot(uvm_component):        
    def do_check(self, sport, rport):
        cocotb.log.info("TestPlot")
        bfm = ConfigDB().get(None, "", "BFM")
        scalef = int(np.pow(2,int(os.environ.get('DWIDTH'))-3))-1
        x = []
        y = []
        i = 0
        while (sport.can_get() or rport.can_get()):
            sdata = sport.try_get()
            rdata = rport.try_get()
            x.append(i)
            y.append(rdata[1]/bfm.scalef)
            assert (sdata[1] == rdata[1]), "stim data NOT equal receive data"
            i = i + 1
        bfm.sine_plot(x,y)
    
class TestScoreBoard(uvm_scoreboard):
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

    def check_phase(self):
        check_data = TestCompare.create()
        check_data.do_check(self.stim_get_port, self.receive_get_port)
        
class TestEnv(uvm_env):
    def build_phase(self):
        self.clk_drv = Clock(cocotb.top.pclk, 5, "ns")
        self.clk_drv.start()
        self.driver = TestDriver.create("driver", self)
        self.seqr = uvm_sequencer("seqr", self)
        self.scoreboard = TestScoreBoard("scoreboard", self)
        self.monitor = TestMonitor("monitor", self)
        self.bfm = TestBfm("bfm")
        ConfigDB().set(None, "*", "SEQR", self.seqr)
        ConfigDB().set(None, "*", "DRV", self.driver)
        ConfigDB().set(None, "*", "MON", self.monitor)
        ConfigDB().set(None, "*", "BFM", self.bfm)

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

@pyuvm.test()
class plot(apb_test):
    """Plot"""

    def build_phase(self):
        uvm_factory().set_type_override_by_type(TestSeqItem, PlotSeqItem)
        uvm_factory().set_type_override_by_type(TestCompare, TestPlot)
        super().build_phase()       

@pyuvm.test()
class plot2(apb_test):
    """Plot2"""

    def build_phase(self):
        uvm_factory().set_type_override_by_type(TestSeqItem, PlotSeqItem2)
        uvm_factory().set_type_override_by_type(TestCompare, TestPlot)
        super().build_phase()       
