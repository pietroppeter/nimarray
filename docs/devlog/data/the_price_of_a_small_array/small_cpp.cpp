// One addition of two small arrays in C++, for the post *The price of a small array*, with two
// libraries: Eigen, and xtensor, which is modelled on NumPy. Each has an array whose length is
// known when the program runs, and one whose length is in its type. xtensor's `xarray` finds
// even the number of axes when the program runs, as nimarray does. Prints one line of JSON,
// nanoseconds for one whole operation, the fastest of eleven rounds. Run by measure.py.
#include <chrono>
#include <cstdio>
#include <string>
#include <Eigen/Core>
#include <xtensor/containers/xarray.hpp>
#include <xtensor/containers/xtensor.hpp>
#include <xtensor/containers/xfixed.hpp>

// Tells the compiler that the answer is read and that memory may have changed.
template <class T> void use(T& x) { asm volatile("" : : "g"(&x) : "memory"); }

template <class F> double ns(F f) {
  using clock = std::chrono::steady_clock;
  double fastest = 1e30;
  for (int round = 0; round < 11; round++) {
    long reps = 0, elapsed = 0;
    auto start = clock::now();
    while (elapsed < 10000000) {
      for (int k = 0; k < 200; k++) f();
      reps += 200;
      elapsed = std::chrono::duration_cast<std::chrono::nanoseconds>(clock::now() - start).count();
    }
    fastest = std::min(fastest, double(elapsed) / reps);
  }
  return fastest;
}

double item(int i, double first) { return first + i % 7; }

// C is the type of the answer: the sum is written out into a new one, not left as a formula.
template <class C> double add(C& a, C& b, int n) {
  for (int i = 0; i < n; i++) { a(i) = item(i, 1.0); b(i) = item(i, 2.0); }
  C check = a + b;
  if (check(n - 1) != item(n - 1, 1.0) + item(n - 1, 2.0)) std::abort();
  return ns([&] { use(a); use(b); C c = a + b; use(c); });
}

std::string line;
void put(int n, double t) {
  char text[64];
  std::snprintf(text, sizeof text, "%s\"%d\": %.2f", line.empty() ? "" : ", ", n, t);
  line += text;
}
void section(const char* name) { std::printf(", \"%s\": {%s}", name, line.c_str()); line.clear(); }

template <int N> double eigenFixed() { Eigen::Array<double, N, 1> a, b; return add(a, b, N); }
template <size_t N> double xtensorFixed() {
  xt::xtensor_fixed<double, xt::xshape<N>> a, b; return add(a, b, int(N));
}

int main() {
  const int sizes[] = {1, 2, 3, 4, 10, 30, 100, 300, 1000, 3000};
  std::printf("{\"target\": \"C++\"");
  for (int n : sizes) { Eigen::ArrayXd a(n), b(n); put(n, add(a, b, n)); }
  section("eigen");
  for (int n : sizes) {
    xt::xarray<double> a = xt::xarray<double>::from_shape({size_t(n)}), b = a;
    put(n, add(a, b, n));
  }
  section("xarray");
  for (int n : sizes) {
    xt::xtensor<double, 1> a = xt::xtensor<double, 1>::from_shape({size_t(n)}), b = a;
    put(n, add(a, b, n));
  }
  section("xtensor");
  put(1, eigenFixed<1>()); put(2, eigenFixed<2>()); put(3, eigenFixed<3>()); put(4, eigenFixed<4>());
  put(10, eigenFixed<10>());
  section("eigen_fixed");
  put(1, xtensorFixed<1>()); put(2, xtensorFixed<2>()); put(3, xtensorFixed<3>());
  put(4, xtensorFixed<4>()); put(10, xtensorFixed<10>());
  section("xtensor_fixed");
  std::printf("}\n");
}
