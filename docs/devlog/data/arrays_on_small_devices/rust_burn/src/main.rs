// The calculation of the post with Rust's burn and no standard library. Without the feature arr, the same program without arrays.
#![no_std]
#![no_main]
extern crate alloc;
use core::{mem::MaybeUninit, panic::PanicInfo};
use cortex_m_rt::entry;
use cortex_m_semihosting::{debug, hprintln};
use embedded_alloc::LlffHeap as Heap;
#[global_allocator]
static HEAP: Heap = Heap::empty();
#[panic_handler]
fn panic(_: &PanicInfo) -> ! { loop {} }
#[entry]
fn main() -> ! {
    const N: usize = 100 * 1024;
    static mut MEM: [MaybeUninit<u8>; N] = [MaybeUninit::uninit(); N];
    unsafe { HEAP.init(&raw mut MEM as usize, N) }
    #[cfg(feature = "arr")]
    {
        use burn::tensor::{Device, Tensor};
        let dev = Device::flex();
        let a = Tensor::<2>::from_floats([[0., 1., 2., 3.], [4., 5., 6., 7.], [8., 9., 10., 11.]], &dev);
        let m = a.clone().mean_dim(1);
        let d = (a - m).sum_dim(0);
        let v = d.into_data();
        hprintln!("{}", v.as_slice::<f32>().unwrap()[3] as i32);
    }
    #[cfg(not(feature = "arr"))]
    hprintln!("{}", 4);
    debug::exit(debug::EXIT_SUCCESS);
    loop {}
}
