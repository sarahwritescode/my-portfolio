

import Link from "next/link";
import { ArrowDown, ArrowUpRight, Code2 } from "lucide-react";
import Image from "next/image";

export default function Hero() {
  return (
    <section
      id="home"
      className="container-page scroll-mt-24 py-16 sm:py-24"
    >
      <div className="grid items-center gap-10 md:grid-cols-2 md:gap-12">
        {/* Left side: Introduction */}
        <div>
          <div className="mb-6 flex items-center gap-2 text-sm font-medium text-brand-700">
            <Code2 size={18} />
            FRONT-END DEVELOPER
          </div>

          <h1 className="text-4xl font-bold leading-tight tracking-tight text-ink-900 sm:text-5xl lg:text-6xl">
            Building clean, thoughtful{" "}
            <span className="text-brand-700">
              web experiences.
            </span>
          </h1>

          <p className="mt-6 max-w-xl text-base leading-7 text-ink-600 sm:text-lg">
            Hi, I&apos;m Sarah, a front-end developer passionate
            about creating responsive, accessible, and user-friendly
            websites with modern web technologies.
          </p>

          {/* Action buttons */}
          <div className="mt-8 flex flex-wrap gap-4">
            <Link
              href="#projects"
              className="inline-flex items-center gap-2 rounded-lg bg-brand-700 px-5 py-3 text-sm font-medium text-white transition hover:bg-brand-800"
            >
              Explore my work
              <ArrowUpRight size={17} />
            </Link>

            <Link
              href="#contact"
              className="inline-flex items-center gap-2 rounded-lg border border-cream-300 px-5 py-3 text-sm font-medium text-ink-700 transition hover:border-brand-600 hover:text-brand-700"
            >
              Get in touch
              <ArrowDown size={17} />
            </Link>
          </div>
        </div>

        {/* Right side: Hero illustration */}
        <div className="relative mx-auto w-full max-w-lg">
          <Image
            src="/hero.png"
            alt="Illustration of a developer working on a laptop"
            width={1536}
            height={1024}
            priority
            sizes="(max-width: 768px) 100vw, 50vw"
            className="h-auto w-full rounded-2xl object-contain"
          />
        </div>
      </div>
    </section>
  );
}

