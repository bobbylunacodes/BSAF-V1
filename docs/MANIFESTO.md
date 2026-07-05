# BSAF Handbook

## Manifesto (Draft v0.2)

> *"Software engineering is no longer about writing code. It's about
> designing systems that AI can build correctly."*

------------------------------------------------------------------------

# Why BSAF Exists

Large Language Models changed software engineering forever.

The bottleneck is no longer typing code.

The bottleneck is designing the right system, providing the right
context, making the right decisions, and verifying the result.

BSAF (Bobby Software AI Framework) exists to define a repeatable
methodology for **AI-native software engineering**.

It is not a prompt library.

It is not a Claude Code preset.

It is not a GitHub template.

It is an operating system for engineers working alongside AI.

------------------------------------------------------------------------

# The Problem

Today's workflow usually looks like this:

Idea

↓

Open Claude Code

↓

Prompt

↓

More prompts

↓

Context becomes huge

↓

Quality decreases

↓

Open a new chat

↓

Lose context

↓

Repeat

The AI is powerful.

The workflow is not.

BSAF solves the workflow.

------------------------------------------------------------------------

# The Vision

A single engineer should be able to operate with the effectiveness of a
small, high-performing engineering team.

Instead of one AI assistant, BSAF treats AI as a collection of
specialized roles:

-   Product Manager
-   Software Architect
-   Senior Engineer
-   QA Engineer
-   Security Engineer
-   Performance Engineer
-   Technical Writer

The human orchestrates. The AI executes. The human approves.

------------------------------------------------------------------------

# Core Principles

## 1. Thinking \> Coding

Every hour spent designing saves days of refactoring.

------------------------------------------------------------------------

## 2. Context is an Asset

Context should never live only inside a chat window.

Context must become durable documentation.

------------------------------------------------------------------------

## 3. Documentation is Memory

Documentation is not bureaucracy.

Documentation is external memory.

Project memory should outlive every AI session.

------------------------------------------------------------------------

## 4. AI Works Best in Roles

Never ask one prompt to do everything.

Separate responsibilities.

Design.

Challenge.

Build.

Review.

Verify.

------------------------------------------------------------------------

## 5. Small Iterations Win

Ship vertical slices.

Avoid massive implementations.

Continuous verification beats large rewrites.

------------------------------------------------------------------------

## 6. Verification is Part of Engineering

If it hasn't been verified, it isn't finished.

------------------------------------------------------------------------

## 7. Humans Own Decisions

AI suggests.

Humans decide.

Architecture, priorities, tradeoffs, and business rules always remain
human responsibilities.

------------------------------------------------------------------------

# The BSAF Lifecycle

Greenfield

Frame

↓

Spec

↓

Design

↓

Challenge

↓

Build

↓

Verify

↓

Wrap

Brownfield

Discover

↓

Frame

↓

Spec

↓

Design

↓

Challenge

↓

Build

↓

Verify

↓

Wrap

------------------------------------------------------------------------

# The Memory System

BSAF separates knowledge into layers.

## Project Memory

Long-lived knowledge.

-   architecture
-   business rules
-   glossary
-   coding standards
-   roadmap
-   security principles

## Task Memory

Knowledge specific to a feature.

-   current-task.md
-   decision-log.md
-   notes.md
-   handoff.md

## Session Memory

Temporary execution state.

Destroyed after Wrap.

------------------------------------------------------------------------

# The Wrap Philosophy

Every session ends with:

-   Update current-task.md
-   Append decision-log.md
-   Rewrite handoff.md
-   Verify repository state
-   Clear context

Never rely on conversation history.

------------------------------------------------------------------------

# Human Responsibilities

The engineer answers questions AI cannot.

-   Is this the right problem?
-   Is the architecture appropriate?
-   Is the complexity justified?
-   Is this maintainable?
-   Does this satisfy the business?

------------------------------------------------------------------------

# AI Responsibilities

The AI should:

-   generate specifications
-   compare architectures
-   write implementations
-   perform reviews
-   propose improvements
-   write tests
-   update documentation

------------------------------------------------------------------------

# Golden Rules

No Code before Spec.

No Spec before Problem.

No Build before Design.

No Merge before Verify.

No Context Reset before Wrap.

------------------------------------------------------------------------

# The Future

BSAF is intentionally tool-agnostic.

Whether using:

-   Claude Code
-   Codex
-   GPT
-   Gemini
-   Cursor
-   VS Code
-   Future AI systems

the workflow remains the same.

The framework should outlive today's models.

------------------------------------------------------------------------

# Beta Roadmap

v0.2 - Manifesto

v0.3 - Vocabulary

v0.4 - Memory System

v0.5 - Greenfield Guide

v0.6 - Brownfield Guide

v0.7 - AI Roles

v0.8 - Playbooks

v0.9 - Templates

v1.0 - Stable Handbook

------------------------------------------------------------------------

# Closing Thought

AI does not replace software engineering.

It compresses it.

The better your thinking, the better your systems.

The better your systems, the better your AI.

The mission of BSAF is simple:

**Help one engineer build software with the discipline, clarity, and
repeatability of an elite engineering organization.**
