// The calculation of the post with Rust's ndarray and no standard library. Without the feature arr, the same program without arrays.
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
    const N: usize = 16 * 1024;
    static mut MEM: [MaybeUninit<u8>; N] = [MaybeUninit::uninit(); N];
    unsafe { HEAP.init(&raw mut MEM as usize, N) }
    #[cfg(feature = "arr")]
    {
        use ndarray::{Array, Array2, Axis};
        let a: Array2<f32> = Array::from_shape_fn((3, 4), |(i, j)| (i * 4 + j) as f32);
        let m = a.mean_axis(Axis(1)).unwrap().insert_axis(Axis(1));
        let d = &a - &m;
        hprintln!("{}", (d.sum_axis(Axis(0))[3]) as i32);
    }
    #[cfg(not(feature = "arr"))]
    hprintln!("{}", 4);
    debug::exit(debug::EXIT_SUCCESS);
    loop {}
}
