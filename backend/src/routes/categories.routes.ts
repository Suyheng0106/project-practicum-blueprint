import { Router } from 'express';
import { prisma } from '../prisma';

export const categoriesRouter = Router();

// EP-24: List Standardized Categories
categoriesRouter.get('/', async (req, res, next) => {
  try {
    const categories = await prisma.category.findMany({
      orderBy: { name: 'asc' },
      select: {
        id: true,
        name: true,
      },
    });

    res.status(200).json(categories);
  } catch (err) {
    next(err);
  }
});
