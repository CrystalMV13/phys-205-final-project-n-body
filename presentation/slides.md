---
theme: seriph
title: |
  PHYS 205 Final Project Presentation
info: |
  I made an n-body simulation using a differential equations solver.
transition: slide-left
comark: true
duration: 12min
---

:::div{.flex.justify-between.items-center}
  :::div
  ## PHYS 205 Final Project

  # Orbits

  ## Crystal McArdle-Ventura
  :::

  :::div{.w-75}
  ![https://itu.physics.uiowa.edu/labs/advanced/classifying-galaxies/part-1-hubbles-tuning-fork](./assets/planets.webp)
  :::
:::



<style>
  .slidev-layout h1 {
    font-size: 7em;
    margin: 0.2em 0em;
  }

  .slidev-layout {
    text-align: left;
  }
</style>

<!-- 
1 min: intro
1 min: why planets
1 min: diffeq
1 min: Euler
1 min: show orbits, talk about bad
1 min: energy
1 min: symplectic Euler
1 min: show orbits
1 min: energy again

-->

---

# Why Planets?

:::v-clicks{.w-90}
- They're cool
- We're on one
- SPAAAAAAAAAAACE
- Where do they go?
- How do they go?
- Simulation methods can be used for all types of physical systems
:::

<img v-click=2 v-motion :initial="{x: 500}" :enter="{x: 0}" class="absolute top-16 right-4" src="./assets/earth.gif" width="400">

---
transition: view-transition
---

# How Planets?

:::div{v-click v-motion :initial="{y: 1000}" :enter="{y: 0}" .text-center.text-30.line-height-30.mt-10.view-transition-diffeq}
Differential Equations
:::

---

# Differential Equations {.view-transition-diffeq}

:::div{v-click}
We want to find:
$$
  x(t): \text{position of something at time } t
$$
but we don't know what $x(t)$ is!
:::

:::div{.h-2}
:::

:::div{v-click}
We DO know an **initial condition(s)**:
$$
  x(t=0) = 0
$$
:::

:::div{v-click}
And we know how $x$ changes, e.g.:
$$
  \begin{aligned}
  \frac{\mathrm{d} x}{\mathrm{d} t} = x^2 && \frac{\mathrm{d}^2 x}{\mathrm{d} t^2} = \text{constant} && \frac{\mathrm{d} x}{\mathrm{d} t} + 2 \frac{\mathrm{d}^2 x}{\mathrm{d} t^2} = \text{constant}
  \end{aligned}
$$
:::

---
transition: view-transition
---

# Gravity (2-body)

:::div{v-click}
$$
  |F_g| = \frac{G m_1 m_2}{r^2} \Rightarrow \mathbf{\vec{a}}_2 = \frac{\mathbf{\vec{F}}_2}{m_2} = - \frac{G m_1}{\| \mathbf{\vec{r}}_{1 2} \|^3} \mathbf{\vec{r}}_{1 2}
$$
:::

:::div{.text-5.mt-8}
  :::div{v-click .view-transition-eq}
  $$
    \frac{\mathrm{d}^2 \mathbf{\vec{r}}}{\mathrm{d}t^2} = \frac{G m}{\| \mathbf{\vec{r}} \|^3} \mathbf{\vec{r}}
  $$
  :::

  :::div{v-click .view-transition-initial-position}
  $$
    \frac{\mathrm{d}^2 \mathbf{\vec{r}}}{\mathrm{d}t^2}(t = 0) = \mathbf{\vec{r}}_0
  $$
  :::

  :::div{v-click .view-transition-initial-velocity}
  $$
    \frac{\mathrm{d} \mathbf{\vec{r}}}{\mathrm{d}t}(t = 0) = \mathbf{\vec{v}}_0
  $$
  :::
:::

---

# Analytical Solution (PHYS 207)

:::div{.flex.justify-around}
  :::div{.text-center}
    Differential Equation
    :::div{.view-transition-eq.mt--2}
    $$
      \frac{\mathrm{d}^2 \mathbf{\vec{r}}}{\mathrm{d}t^2} = \frac{G m}{\| \mathbf{\vec{r}} \|^3} \mathbf{\vec{r}}
    $$
    :::
  :::

  :::div{.text-center}
    Initial position
    :::div{.view-transition-initial-position.mt--2}
    $$
      \frac{\mathrm{d}^2 \mathbf{\vec{r}}}{\mathrm{d}t^2}(t = 0) = \mathbf{\vec{r}}_0
    $$
    :::
  :::

  :::div{.text-center}
    Initial velocity
    :::div{.view-transition-initial-velocity.mt--2}
    $$
      \frac{\mathrm{d} \mathbf{\vec{r}}}{\mathrm{d}t}(t = 0) = \mathbf{\vec{v}}_0
    $$
    :::
  :::
:::

:::div{v-click .text-5}
  $$
    \begin{aligned}
    \mathbf{\vec{r}}_1 &= \mathbf{\vec{r}}_\text{cm} + \frac{\| \mathbf{\vec{r}}_1(0) \times \mathbf{\vec{v}}_1(0) \|^2}{G m_2} \frac{1}{1 + \varepsilon \cos(\theta)} \\
    \mathbf{\vec{r}}_2 &= \mathbf{\vec{r}}_\text{cm} + \frac{\| \mathbf{\vec{r}}_2(0) \times \mathbf{\vec{v}}_2(0) \|^2}{G m_1} \frac{1}{1 + \varepsilon \cos(\theta)} \\
    \end{aligned}
  $$
:::


---

# The Euler Method

:::div{.flex.justify-around}
  :::div{.text-center}
    Differential Equation
    :::div{.view-transition-eq.mt--2}
    $$
      \frac{\mathrm{d}^2 \mathbf{\vec{r}}}{\mathrm{d}t^2} = \frac{G m}{\| \mathbf{\vec{r}} \|^3} \mathbf{\vec{r}}
    $$
    :::
  :::

  :::div{.text-center}
    Initial position
    :::div{.view-transition-initial-position.mt--2}
    $$
      \frac{\mathrm{d}^2 \mathbf{\vec{r}}}{\mathrm{d}t^2}(t = 0) = \mathbf{\vec{r}}_0
    $$
    :::
  :::

  :::div{.text-center}
    Initial velocity
    :::div{.view-transition-initial-velocity.mt--2}
    $$
      \frac{\mathrm{d} \mathbf{\vec{r}}}{\mathrm{d}t}(t = 0) = \mathbf{\vec{v}}_0
    $$
    :::
  :::
:::

:::div{.flex.justify-between.items-center.mt--2}
  :::div{v-motion :initial="{x: 200, scale: 1}" :click-3="{x: 0, scale: 0.75}" .text-10}
    $$ {hide|1|2|all}{class:''}
    \begin{aligned}
    \mathbf{\vec{r}}_{i + 1} &= \mathbf{\vec{r}}_i + \mathbf{\vec{v}}_i \Delta t \\
    \mathbf{\vec{v}}_{i + 1} &= \mathbf{\vec{v}}_i + \mathbf{\vec{a}}_i \Delta t 
    \end{aligned}
    $$
  :::

  :::div{v-click="4" .text-5}
    $$
    \begin{aligned}
    &\mathbf{\vec{r}}_1(0) = \mathbf{\vec{0}}
    &&
    \mathbf{\vec{v}}_1(0) = \mathbf{\vec{0}} \\

    &\mathbf{\vec{r}}_2(0) = \begin{pmatrix} 1 \mathrm{AU} \\ 0 \mathrm{AU} \\ 0 \mathrm{AU} \end{pmatrix}
    &&
    \mathbf{\vec{v}}_2(0) = \begin{pmatrix} 0 \frac{\mathrm{AU}}{\mathrm{yr}} \\ 2 \pi \frac{\mathrm{AU}}{\mathrm{yr}} \\ 0 \frac{\mathrm{AU}}{\mathrm{yr}} \end{pmatrix}
    \end{aligned}
    $$
  :::
:::

---

# Who's Julia?

:::div{.grid.grid-cols-[6fr_4fr].gap-4}
  :::div
    :::div{v-click}
    Julia is specifically geared toward:
    - high-performance scientific computing
      - still allows for scripting
    - reproducibility
    :::

    :::div{v-click}
    Julia has some neat features:
    - built-in arrays
    - stronger typing system, catching errors faster
    - multiple dispatch
    :::
  :::

  :::div{v-click .pt-20}
  Julia has a rich ecosystem of packages, including:
  - Unitful.jl
  - DifferentialEquations.jl
  - Plot.jl
  :::
:::

<img src="./assets/julia-logo.svg" class="absolute top-4 right-10" width="200">


---

# A simulation!

:::div{.flex.justify-around}

<img src="./assets/figures/earth-circular-animation.gif"
  width="600"
  alt="An animation displaying the analytical solutions to a Sun-Earth system, compared to the simulated solutions."
  v-motion :initial="{x: 250, y: 50, opacity: 1, scale: 1.5}" :click-0="{x: 0, y: 0, scale: 1}">

<img src="./assets/figures/earth-circular-energy.png"
  width="600"
  alt="An animation displaying the analytical solutions to a Sun-Earth system, compared to the simulated solutions."
  v-click v-motion :initial="{opacity: 0}" :enter="{opacity: 1}">

:::

---

# What went wrong?

:::div{.flex.justify-around}
  :::div{.text-center}
    Differential Equation
    :::div{.view-transition-eq.mt--2}
    $$
      \frac{\mathrm{d}^2 \mathbf{\vec{r}}}{\mathrm{d}t^2} = \frac{G m}{\| \mathbf{\vec{r}} \|^3} \mathbf{\vec{r}}
    $$
    :::
  :::

  :::div{.text-center}
    Initial position
    :::div{.view-transition-initial-position.mt--2}
    $$
      \frac{\mathrm{d}^2 \mathbf{\vec{r}}}{\mathrm{d}t^2}(t = 0) = \mathbf{\vec{r}}_0
    $$
    :::
  :::

  :::div{.text-center}
    Initial velocity
    :::div{.view-transition-initial-velocity.mt--2}
    $$
      \frac{\mathrm{d} \mathbf{\vec{r}}}{\mathrm{d}t}(t = 0) = \mathbf{\vec{v}}_0
    $$
    :::
  :::
:::


::div{.grid.text-10 v-motion :initial="{x: 0}" :click-3="{x: -200}"}
  :::div{v-click.hide .col-start-1.row-start-1}  
  $$
    \begin{aligned}
    \mathbf{\vec{r}}_{i + 1} &= \mathbf{\vec{r}}_i + \mathbf{\vec{v}}_i \Delta t \\
    \mathbf{\vec{v}}_{i + 1} &= \mathbf{\vec{v}}_i + \mathbf{\vec{a}}_i \Delta t 
    \end{aligned}
  $$
  :::

  :::div{v-after v-click.hide .col-start-1.row-start-1}
  $$
    \begin{aligned}
    \mathbf{\vec{r}}_{i + 1} &= \mathbf{\vec{r}}_i + \mathbf{\vec{v}}_{i+1} \Delta t \\
    \mathbf{\vec{v}}_{i + 1} &= \mathbf{\vec{v}}_i + \mathbf{\vec{a}}_i \Delta t 
    \end{aligned}
  $$
  :::

  :::div{v-after .col-start-1.row-start-1}
  $$
    \begin{aligned}
    \mathbf{\vec{v}}_{i + 1} &= \mathbf{\vec{v}}_i + \mathbf{\vec{a}}_i \Delta t \\
    \mathbf{\vec{r}}_{i + 1} &= \mathbf{\vec{r}}_i + \mathbf{\vec{v}}_{i+1} \Delta t
    \end{aligned}
  $$
  :::
::

::div{v-click v-motion :initial="{x: 500}" :enter="{x: 0}" .absolute.right-10.bottom-18.text-15.line-height-14.text-center}
**Symplectic** \
Euler!
::

<!--
According to [Wiktionary](https://en.wiktionary.org/wiki/symplectic), Symplectic means: "That is equipped with an alternating nondegenerate bilinear form." Or, in real terms, it conserves energy.
-->

---

# A better simulation!

:::div{.flex.justify-around}

<img src="./assets/figures/earth-circular-animation-symplectic.gif"
  width="600"
  alt="An animation displaying the analytical solutions to a Sun-Earth system, compared to the simulated solutions."
  v-motion :initial="{x: 250, y: 50, opacity: 1, scale: 1.5}" :click-0="{x: 0, y: 0, scale: 1}">

<img src="./assets/figures/earth-circular-symplectic-energy.png"
  width="600"
  alt="An animation displaying the analytical solutions to a Sun-Earth system, compared to the simulated solutions."
  v-click v-motion :initial="{opacity: 0}" :enter="{opacity: 1}">

:::

---

:::div{.flex.justify-around}
  <img src="./assets/figures/two-bodies.gif"
    width="550"
    class="mt--9"
    alt="An animation displaying four different two-body problems: one with a circular solution, one with a parabolic solution, one with an elliptical solution, and one with a hyperbolic solution.">
:::

---

# $N$-body problem

::div{.grid}
  :::div{v-click.hide .flex.justify-around.col-start-1.row-start-1}
    :::div{.text-center}
      Differential Equation
      :::div{.view-transition-eq.mt--2}
      $$
        \frac{\mathrm{d}^2 \mathbf{\vec{r}}}{\mathrm{d}t^2} = \frac{G m}{\| \mathbf{\vec{r}} \|^3} \mathbf{\vec{r}}
      $$
      :::
    :::

    :::div{.text-center}
      Initial position
      :::div{.view-transition-initial-position.mt--2}
      $$
        \frac{\mathrm{d}^2 \mathbf{\vec{r}}}{\mathrm{d}t^2}(t = 0) = \mathbf{\vec{r}}_0
      $$
      :::
    :::

    :::div{.text-center}
      Initial velocity
      :::div{.view-transition-initial-velocity.mt--2}
      $$
        \frac{\mathrm{d} \mathbf{\vec{r}}}{\mathrm{d}t}(t = 0) = \mathbf{\vec{v}}_0
      $$
      :::
    :::
  :::

  :::div{v-after .col-start-1.row-start-1}
    :::div{.text-center}
      Differential Equations
      :::div{.view-transition-eq.mt-8}
      $$
        \frac{\mathrm{d}^2 \mathbf{\vec{r}}_i}{\mathrm{d}t^2} = \sum_{j \neq i} \frac{G m_j}{\| \mathbf{\vec{r}}_j - \mathbf{\vec{r}}_i \|^3} (\mathbf{\vec{r}}_j - \mathbf{\vec{r}}_i)
      $$
      :::
    :::

    :::div{.flex.justify-around}
      :::div{.text-center}
        Initial positions
        :::div{.view-transition-initial-position.mt--2}
        $$
          \mathbf{\vec{r}}_0
          =
          \begin{pmatrix} x_1 & y_1 & z_1 \\ \vdots & \vdots & \vdots \\ x_n & y_n & z_n \end{pmatrix}
        $$
        :::
      :::

      :::div{.text-center}
        Initial velocities
        :::div{.view-transition-initial-velocity.mt--2}
        $$
          \mathbf{\vec{v}}_0
          =
          \begin{pmatrix} v_{x_1} & v_{y_1} & v_{z_1} \\ \vdots & \vdots & \vdots \\ v_{x_n} & v_{y_n} & v_{z_n} \end{pmatrix}
        $$
        :::
      :::
    :::
  :::
::

---

# The Solar System

:::div{.flex.justify-around}
  <img src="./assets/figures/solar-system-10-year.gif"
    width="700"
    alt="An animation displaying the analytical solutions to a Sun-Earth system, compared to the simulated solutions."
    v-click v-motion :initial="{opacity: 0}" :enter="{opacity: 1}">
:::