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
  F_g = \frac{G M m}{r^2} \Rightarrow \mathbf{\vec{a}} = \frac{\mathbf{\vec{F}}_g}{m} = \frac{G M}{\| \mathbf{\vec{r}} \|^3} \mathbf{\vec{r}}
$$
:::

:::div{v-click .view-transition-eq}
$$
  \frac{\mathrm{d}^2 \mathbf{\vec{r}}}{\mathrm{d}t^2} = \frac{G M}{\| \mathbf{\vec{r}} \|^3} \mathbf{\vec{r}}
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

---

# The Euler Method

:::div{.flex.justify-around}
  :::div{.text-center}
    Differential Equation
    :::div{.view-transition-eq.mt--2}
    $$
      \frac{\mathrm{d}^2 \mathbf{\vec{r}}}{\mathrm{d}t^2} = \frac{G M}{\| \mathbf{\vec{r}} \|^3} \mathbf{\vec{r}}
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


$$ {hide|1|2|all}{class:'text-10 mt--2'}
\begin{aligned}
\mathbf{\vec{r}}_{i + 1} &= \mathbf{\vec{r}}_i + \mathbf{\vec{v}}_i \Delta t \\
\mathbf{\vec{v}}_{i + 1} &= \mathbf{\vec{v}}_i + \mathbf{\vec{a}}_i \Delta t 
\end{aligned}
$$